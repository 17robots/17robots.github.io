# Language & Apps

Beyond infrastructure tooling, 17robots builds the language foundation and native desktop/terminal applications that power daily development and knowledge work.

## Dyn

[Dyn](https://17robots.github.io/dyn/) is the compiled systems programming language behind every 17robots tool. It favors explicitness, fast compilation, and predictable memory lifetimes without hidden runtimes or garbage collection pauses.

```dyn
use "std/console"
use "std/fs"

fn main() i32 {
  region {
    manifest := fs.read_text("stack.dcf") catch {
      console.eprintln("failed to read stack.dcf")
      return 1
    }
    console.println("loaded {} bytes", manifest.len)
  }
  return 0
}
```

Key capabilities:

- **Native targets:** Linux, macOS, Windows, and WebAssembly.
- **Explicit lifetimes & safety checks:** Native lexical regions, `defer`/`errdefer`, checked indexing, and built-in `--check-memory`, `--check-overflow`, and `--race` test modes.
- **Zero-dependency binaries:** Ordinary Dyn standard library (`core/`, `heap/`, `std/`) compiles cleanly into compact single executables.
- **Vendored dependencies:** Explicit `dyn.dcf` + `dyn get` locking with no external package registry required.

## DCF

[DCF](https://17robots.github.io/dcf/) is a small, strict configuration language shared across the entire 17robots ecosystem. Every tool installs its own schemas via `<tool> schemas`, enabling instant hover docs, validation, and autocomplete in any LSP-capable editor with a single top-of-file annotation:

```dcf
//@schema $desk/cluster
name = local-dev
timeout = 30s
memory = 512MiB
```

## Trackr

Trackr *(private preview — private repository, no public binaries yet)* is a fast, local-first, page-based workspace engine written in Dyn with a swappable SolidJS 2.0 web client and a self-contained native desktop application (`trackr-desktop`).

- **Pure-Dyn Core (`core/`):** Owns workspaces, DCF-backed models, unified pages (text, canvas, and collection views with multi-column block rows), typed + ad-hoc properties, global collection queries, and an append-only `events_log`.
- **Single-Binary Desktop & Server:** `trackr-desktop` embeds both the multi-worker Dyn HTTP server and built web UI into one native executable (GTK/WebKitGTK on Linux, Cocoa/WKWebView on macOS, Win32/WebView2 on Windows).
- **Offline Copies & Multi-Device Sync:** Keep local `.trackr` SQLite vaults, connect to remote vault servers with accounts and roles, and sync offline copies automatically with line-level conflict merging.
- **Built-in AI / MCP Server:** Ships a stdio Model Context Protocol server and JSON CLI so AI agents can search, read, create, and update pages with every write audited as `actor: "ai"`.

Trackr is currently in private development and not yet distributed via Homebrew, `mise`, or public GitHub Releases.

## DNA

[DNA](https://17robots.github.io/dna/) ([GitHub](https://github.com/17robots/dna)) is an experimental native modal editor written in Dyn with zero web runtime.

- **Dual Frontends:** Hardware-accelerated OpenGL desktop window (Linux Wayland/X11, macOS Apple Silicon, Windows) and terminal UI (`dna --tui`).
- **Helix & Vim Keymaps:** Switchable built-in Helix-style and Vim keymaps, space leader menus, smartcase project search, and replace preview.
- **Developer Workflow Built In:** LSP diagnostics, symbols and references, Tree-sitter highlighting, inline Git and Jujutsu (`jj`) hunk diffs/blame, editable directory explorer, and DCF-validated configuration (`~/.config/dna/config.dcf`).

```sh
brew install 17robots/tap/dna
dna path/to/project
```

*(Also available via `curl -fsSL https://17robots.github.io/install.sh | bash -s -- dna` or `mise`; see [Install & Editors](install.md#install-dna--apps).)*

## Editor Integrations

- **[Dyn Editors](https://github.com/17robots/dyn-editors):** Official language support for VS Code, Zed, Helix, Neovim, and Sublime Text backed by [tree-sitter-dyn](https://github.com/17robots/tree-sitter-dyn) and [tree-sitter-dcf](https://github.com/17robots/tree-sitter-dcf).
