-- `moonstone serve`. Lua has no HTTP server in its standard library, so the
-- preview builds the site and hands `dist/` to a small Python helper that
-- sends strict security headers and answers only GET and HEAD requests.

local urls = require("moonstone.urls")
local fs = require("moonstone.fs")

local M = {}

local function quote(path)
  return "'" .. path:gsub("'", "'\\''") .. "'"
end

local PYTHON_PREVIEW = [[
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

root = sys.argv[1]
port = int(sys.argv[2])
HEADERS = [
    ("X-Content-Type-Options", "nosniff"),
    ("Referrer-Policy", "no-referrer"),
    ("X-Frame-Options", "SAMEORIGIN"),
    ("Cache-Control", "no-store"),
    ("Content-Security-Policy", "default-src 'self'; img-src 'self' data:; style-src 'self'; script-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'self'; manifest-src 'self'; media-src 'self'; worker-src 'none'"),
    ("Cross-Origin-Opener-Policy", "same-origin"),
    ("Cross-Origin-Resource-Policy", "same-origin"),
    ("Permissions-Policy", "camera=(), microphone=(), geolocation=(), payment=(), usb=()"),
    ("X-Permitted-Cross-Domain-Policies", "none"),
]

ALLOWED_HOSTS = ("127.0.0.1", "localhost", "::1")

def host_allowed(value):
    host = (value or "").strip().lower()
    if not host:
        return False
    if host.startswith("["):
        end = host.find("]")
        name = host[1:end] if end != -1 else host
    else:
        name = host.rsplit(":", 1)[0] if ":" in host else host
    return name in ALLOWED_HOSTS

class Handler(SimpleHTTPRequestHandler):
    timeout = 10

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=root, **kwargs)

    def end_headers(self):
        for name, value in HEADERS:
            self.send_header(name, value)
        super().end_headers()

    def host_ok(self):
        return host_allowed(self.headers.get("Host"))

    def bad_host(self):
        body = b"bad request\n"
        self.send_response(400)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
        print(self.command + " " + self.path + " -> 400 bad host", flush=True)

    def do_GET(self):
        if not self.host_ok():
            self.bad_host()
            return
        super().do_GET()

    def do_HEAD(self):
        if not self.host_ok():
            self.bad_host()
            return
        super().do_HEAD()

    def deny(self):
        if not self.host_ok():
            self.bad_host()
            return
        body = b"method not allowed\n"
        self.send_response(405)
        self.send_header("Allow", "GET, HEAD")
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
        print(self.command + " " + self.path + " -> 405", flush=True)

    def __getattr__(self, name):
        if name.startswith("do_"):
            return self.deny
        raise AttributeError(name)

    def log_message(self, *args):
        pass

    def log_request(self, code="-", size="-"):
        print(self.command + " " + self.path + " -> " + str(code), flush=True)

ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
]]

function M.available()
  local handle = io.popen("command -v python3 2>/dev/null")
  if not handle then return false end
  local result = handle:read("*a")
  handle:close()
  return result:match("%S") ~= nil
end

function M.serve(site, port, base_url)
  port = port or 4000
  local configured = urls.normalize_base(base_url or site.config.base_url)
  if configured ~= "/" then
    print("note: the preview serves the site at / so links work; run `moonstone build --base-url " ..
      configured .. "` to test the subpath.")
  end
  site:build("/")
  if not M.available() then
    print("Built dist/. Start any static server in it, for example:")
    print("  python3 -m http.server " .. port .. " --bind 127.0.0.1 --directory " .. site.root .. "/dist")
    return
  end
  local script = os.tmpname()
  fs.write(script, PYTHON_PREVIEW)
  print("moonstone serve — http://127.0.0.1:" .. port .. "/")
  print("base_url = /  (Ctrl+C to stop)")
  os.execute("python3 " .. quote(script) .. " " .. quote(site.root .. "/dist") .. " " .. tostring(port))
  os.remove(script)
end

return M
