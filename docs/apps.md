# Language & Apps

Beyond infrastructure tooling, 17robots builds the language foundation and native desktop/terminal applications that power daily development and knowledge work.

## Dyn — Explicit Systems Language

[Dyn](https://17robots.github.io/dyn/) is the compiled systems programming language behind every 17robots tool. It favors explicitness, fast compilation, and predictable memory lifetimes without hidden runtimes or garbage collection pauses.

```dyn
use "heap/mem"
use "std/console"

fn main() i32 {
  arena := mem.arena_alloc(0)
  defer mem.arena_release(arena)

  console.println("hello from dyn")
  return 0
}
```

Key capabilities:

- **Native targets:** Linux, macOS, Windows, and WebAssembly.
- **Explicit lifetimes & safety checks:** Arena allocators, lexical `defer`/`errdefer`, checked indexing, and built-in `--check-memory`, `--check-overflow`, and `--race` test modes.
- **Zero-dependency binaries:** Ordinary Dyn standard library (`core/`, `heap/`, `std/`) compiles cleanly into compact single executables.
- **Vendored dependencies:** Explicit `dyn.dcf` + `dyn get` locking with no external package registry required.

## DCF — Typed Configuration with LSP

[DCF](https://17robots.github.io/dcf/) is a small, strict configuration language shared across the entire 17robots ecosystem. Every tool installs its own schemas via `<tool> schemas`, enabling instant hover docs, validation, and autocomplete in any LSP-capable editor with a single top-of-file annotation:

```dcf
//@schema $desk/cluster
name = local-dev
timeout = 30s
memory = 512MiB
```

## Trackr — Local-First Workspace Engine

[Trackr](https://github.com/17robots/trackr) is a fast, local-first, page-based workspace engine written in Dyn with a swappable SolidJS 2.0 web client and a self-contained native desktop application (`trackr-desktop`).

- **Pure-Dyn Core (`core/`):** Owns workspaces, DCF-backed models, unified pages (text, canvas, and collection views with multi-column block rows), typed + ad-hoc properties, global collection queries, and an append-only `events_log`.
- **Single-Binary Desktop & Server:** `trackr-desktop` embeds both the multi-worker Dyn HTTP server and built web UI into one native executable (GTK/WebKitGTK on Linux, Cocoa/WKWebView on macOS, Win32/WebView2 on Windows).
- **Offline Copies & Multi-Device Sync:** Keep local `.trackr` SQLite vaults, connect to remote vault servers with accounts and roles, and sync offline copies automatically with line-level conflict merging.
- **Built-in AI / MCP Server:** Ships a stdio Model Context Protocol server and JSON CLI so AI agents can search, read, create, and update pages with every write audited as `actor: "ai"`.

```sh
mise use -g github:17robots/trackr
trackr init personal.trackr --name "Personal"
trackr serve personal.trackr --port 7331
```

## DNA — Native Modal Code Editor

[DNA](https://github.com/17robots/dna) is an experimental native modal editor written in Dyn with zero web runtime.

- **Dual Frontends:** Hardware-accelerated OpenGL desktop window (Wayland or X11) and terminal UI (`dna --tui`).
- **Helix & Vim Keymaps:** Switchable built-in Helix-style and Vim keymaps, space leader menus, smartcase project search, and replace preview.
- **Developer Workflow Built In:** LSP diagnostics, symbols and references, Tree-sitter highlighting, inline Git and Jujutsu (`jj`) hunk diffs/blame, editable directory explorer, and DCF-validated configuration (`~/.config/dna/config.dcf`).

```sh
mise use -g 'github:17robots/dna[prerelease=true,strip_components=1,bin_path=.]@0.1.0-preview.34'
dna path/to/project
```

## Kit & Editor Integrations

- **[Kit](https://github.com/17robots/kit):** Shared Dyn libraries for signed `self-update`, Ed25519 release verification, `schemas` installation, `kit/site` static site generation, and libpq PostgreSQL/TLS, plus reusable GitHub Actions release workflows.
- **[Dyn Editors](https://github.com/17robots/dyn-editors):** Official language support for VS Code, Zed, Helix, Neovim, and Sublime Text backed by [tree-sitter-dyn](https://github.com/17robots/tree-sitter-dyn) and [tree-sitter-dcf](https://github.com/17robots/tree-sitter-dcf).
