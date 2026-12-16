---
title: "Getting started"
order: 1
summary: "Install Lua on Moonstone, create a site and preview it in three commands."
---

Lua on Moonstone turns Markdown files and small HTML templates into a static site made
of plain HTML, CSS and JavaScript. There is no database and no server to keep
running.

## 1. Install the command

Lua 5.4 or newer is required (5.3 also works). It has no Lua package
dependencies.

```bash
make install        # installs moonstone into /usr/local
```

Or use it straight from a clone of this repository:

```bash
lua bin/moonstone --version
```

On Arch: `pacman -S lua`. On Debian or Ubuntu: `apt install lua5.4`.

## 2. Create a site

```bash
moonstone init my-site
cd my-site
moonstone serve
```

Open <http://127.0.0.1:4000>. The starter site already has a home page, an
about page, a posts collection and a theme that works on phones and in dark
mode.

## 3. Write your first post

Create `content/posts/my-first-post.md`:

```markdown
---
title: "My first post"
date: "2026-02-01"
tags: [notes]
summary: "One line for lists and feeds."
---

Your text here. Markdown works: **bold**, lists, links and code.
```

The file name becomes the address: `/posts/my-first-post`. Reload the preview
to see it.

## 4. Publish

```bash
moonstone build
```

The site is written into `dist/`. Upload that folder to any static host, or
use the GitHub Pages workflow that comes with the starter site.

## Next pages

- [Project layout](../project-layout/) shows where each file lives.
- [Commands](../commands/) lists every command and flag.
- [Templates](../templates/) explains the variables you can use.
