# Lua on Moonstone documentation

This folder is the documentation site for Lua on Moonstone. The site is built
with Lua on Moonstone itself, so the guide runs on the framework it documents.

```bash
# from the repository root, after installing the CLI (or building it there)
cd docs
lua5.4 ../bin/moonstone serve --base-url /            # preview on http://127.0.0.1:4000
lua5.4 ../bin/moonstone build --base-url /lua-on-moonstone    # static files in docs/dist
```

Edit the Markdown pages in `content/guide/` and the views in `app/views/`.
`.github/workflows/pages.yml` builds this folder and publishes `docs/dist` to
GitHub Pages.
