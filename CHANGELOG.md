# Changelog

All notable changes to Lua on Moonstone are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-15

First stable release, at feature parity with Rust on Rush, Python on Trails and
Go on Cherrygum.

### Added

- `moonstone init`, `generate page`, `generate collection`, `serve` and
  `build`, with `--version`, `--force`, `--port` and `--base-url`.
- Collections, pagination, tag pages, Atom feeds, drafts, `dynamic_only`,
  languages, locale files and language-suffixed entries.
- Sitemap, `robots.txt`, clean URLs, `404.html`, `.nojekyll` and generated
  GitHub Pages and GitLab Pages pipelines.

### Security

- `serve` now serves `dist/` through a small Python helper that sends a strict
  `Content-Security-Policy`, `X-Content-Type-Options: nosniff`,
  `Referrer-Policy: no-referrer`, `X-Frame-Options: SAMEORIGIN`,
  `Cache-Control: no-store`, `Cross-Origin-Opener-Policy` and
  `Cross-Origin-Resource-Policy`.
- The preview server answers only `GET` and `HEAD`; other methods get
  `405 Method Not Allowed`.
- `build` skips symlinks in `public/` and refuses output paths that leave
  `dist/`.
