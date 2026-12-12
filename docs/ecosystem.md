# Ecosystem Map

17robots is a collection of native systems tools, infrastructure primitives, and everyday developer applications built around the **[Dyn](https://17robots.github.io/dyn/)** programming language and the **[DCF](https://17robots.github.io/dcf/)** typed configuration format.

Every project shares the same priorities: small native binaries, explicit memory and error handling, zero external runtime dependencies, schema-validated configuration, and reproducible signed releases.

## Language & Configuration

| Project | Role | Replaces | Links |
| :--- | :--- | :--- | :--- |
| **Dyn** | Native systems programming language, compiler, and SDK with arenas, race/memory checks, and zero-runtime output | C / Zig / Go for small static tools | [Docs](https://17robots.github.io/dyn/) · [GitHub](https://github.com/17robots/dyn) |
| **DCF** | Strict, typed configuration language with schemas, units (`512MiB`, `30s`), `use`/`extend` composition, and a built-in LSP | YAML / HCL / TOML | [Docs](https://17robots.github.io/dcf/) · [GitHub](https://github.com/17robots/dcf) |

## Infrastructure & Delivery Stack

Each infrastructure tool works standalone on day one and composes cleanly through typed `.dcf` manifests and handoffs.

| Project | Role | Replaces | Links |
| :--- | :--- | :--- | :--- |
| **Draw** | Declarative OCI container & golden VM image baker with content-addressed caching, SBOM gates, and Ed25519 signing | Dockerfile / Packer | [Docs](https://17robots.github.io/draw/) · [GitHub](https://github.com/17robots/draw) |
| **Dam** | DAG-based Infrastructure as Code with AWS, GCP, DigitalOcean, Cloudflare, Podman & SSH plugins, drift repair, and encrypted state | Terraform / OpenTofu | [Docs](https://17robots.github.io/dam/) · [GitHub](https://github.com/17robots/dam) |
| **Desk** | Single-binary container & workload orchestrator with Postgres/Redis CRDs, WireGuard mesh, ACME TLS, federation rollouts, and TUI | Kubernetes / Nomad / Compose | [Docs](https://17robots.github.io/desk/) · [GitHub](https://github.com/17robots/desk) |
| **Dial** | Shamir-sealed secrets manager, Vault Transit-compatible KMS, internal Ed25519 PKI CA, SOPS-style `.dcf` encryption, and 2FA vault | Vault / SOPS / Doppler | [Docs](https://17robots.github.io/dial/) · [GitHub](https://github.com/17robots/dial) |
| **Door** | Zero-trust identity-aware access gateway for private SSH, Postgres, Redis, HTTP & TCP with JIT approvals and outbound connectors | Teleport / Boundary | [Docs](https://17robots.github.io/door/) · [GitHub](https://github.com/17robots/door) |
| **Deck** | Local `deck.dcf` recipe runner and gated server pipeline service with non-bypassable approvals, bound artifacts, and audit chains | `just` + Spacelift / Atlantis | [Docs](https://17robots.github.io/deck/) · [GitHub](https://github.com/17robots/deck) |

## Apps & Editors

| Project | Role | Highlights | Links |
| :--- | :--- | :--- | :--- |
| **Trackr** | Fast, local-first, page-based workspace engine and desktop app | Unified text/canvas/collection pages, multi-vault sync, AI MCP server, Dyn core + SolidJS 2.0 UI | [GitHub](https://github.com/17robots/trackr) |
| **DNA** | Native modal code editor written in Dyn (experimental preview) | OpenGL Wayland/X11 GUI & `--tui` terminal mode, built-in Helix & Vim keymaps, LSP, git/`jj` diffs | [GitHub](https://github.com/17robots/dna) |

## Shared Libraries & Editor Support

| Project | Role | Highlights | Links |
| :--- | :--- | :--- | :--- |
| **Kit** | Shared Dyn packages and reusable GitHub release workflows | Signed `self-update`, Ed25519 verification, `schemas` installer, `kit/site` static site generator, libpq/TLS | [GitHub](https://github.com/17robots/kit) |
| **Dyn Editors** | Official editor extensions and Tree-sitter grammars | VS Code, Zed, Helix, Neovim & Sublime Text support plus `tree-sitter-dyn` and `tree-sitter-dcf` | [GitHub](https://github.com/17robots/dyn-editors) |
