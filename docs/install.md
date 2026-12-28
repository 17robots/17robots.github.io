# Install & Editors

> **Platform support & `0.x` status:** Prebuilt binaries are published for **Linux (`x86_64`, glibc 2.34+ for infra / 2.39+ for Dyn & DNA; `aarch64` for infra & DCF)** and **Apple Silicon macOS (`aarch64`)**. Dyn and DNA also publish Windows `x86_64` preview archives; infra tools do not publish Windows or Intel macOS binaries yet. All tools are `0.x` — actively developed, heavily tested, and ready for homelabs, dev, and early adopters.

Pick your starting point below — each takes under a minute:

- **[Try Dyn + DCF (Language & Config)](#try-dyn--dcf-language--config)** — write native binaries in Dyn and schema-checked configs in DCF.
- **[Install the Infra Stack](#install-the-infra-stack)** — install Draw, Dam, Desk, Dial, Door, Deck, and DCF via Homebrew, verified `install.sh`, or `mise`.
- **[Install DNA (Modal Editor) & Apps](#install-dna--apps)** — native OpenGL + `--tui` editor and Trackr preview status.

## Try Dyn + DCF (Language & Config)

### Homebrew (macOS ARM64 & Linux `x86_64`)

```sh
brew install 17robots/tap/dyn 17robots/tap/dcf
dyn version
dcf -V
```

### Verified Installer (`install.sh`, no `brew` or `mise` required)

```sh
curl -fsSL https://17robots.github.io/install.sh | bash -s -- dyn dcf
```

### With `mise` (Pinned Dyn SDK Checksums)

Dyn ships a self-contained SDK (`bin/`, `lib/`, `share/` must stay together), so `mise` needs `strip_components = 1`, `bin_path = "bin"`, and platform asset patterns. Copy [`mise.example.toml`](https://github.com/17robots/dyn/blob/main/mise.example.toml) from the Dyn repository (or merge both tables into `~/.config/mise/config.toml`; see the [latest release notes](https://github.com/17robots/dyn/releases) for current checksums):

```toml
[tools."github:17robots/dyn"]
version = "0.1.0-preview.100"
prerelease = true
strip_components = 1
bin_path = "bin"

[tools."github:17robots/dyn".platforms]
linux-x64 = { asset_pattern = "dyn-0.1.0-preview.100-linux-x86_64-glibc2.39.tar.gz", checksum = "sha256:da40b3a458d5f3ecdd389bf4526ae29be451b05513c33801d4312e2aeb1c983b" }
macos-arm64 = { asset_pattern = "dyn-0.1.0-preview.100-macos-aarch64.tar.gz", checksum = "sha256:b34670929693e4f7cb9486d4b9729a05287d7877d5cd13b8052488915b01628e" }
windows-x64 = { asset_pattern = "dyn-0.1.0-preview.100-windows-x86_64.zip", checksum = "sha256:ff55c8a327207fa0d8a23eab0fe43972b16845bcc95950c2ed832667c54d6c63" }
```

Then install and run your first program:

```sh
mise trust && mise install github:17robots/dyn
mise use -g github:17robots/dcf
mise exec -- dyn version
```

---

## Install the Infra Stack

The fastest way to install the infrastructure stack is **[Homebrew](https://brew.sh)** (macOS & Linux), the **Ed25519-verified one-shot installer**, or **[mise](https://mise.jdx.dev)** (auto-verifies GitHub SLSA provenance).

### Install with Homebrew (macOS & Linux)

Includes bash, zsh, and fish tab completions automatically:

```sh
brew tap 17robots/tap
brew install dcf dam desk dial door draw deck
```

Or install any single tool directly:

```sh
brew install 17robots/tap/dam
```

### One-Shot Verified Installer (No `mise` or `brew` Required)

Downloads official GitHub Release tarballs, verifies the Ed25519 signature (`SHA256SUMS.txt.minisig` against pinned release key `13081604649E754A`, via `minisign` or OpenSSL 3+) on all signed infra releases (`dam`, `desk`, `dial`, `door`, `draw`, `deck`) and verifies SHA-256 checksums for every archive (including `dcf`, `dyn`, and `dna`), installs into `~/.local/bin` (no `sudo` needed), and auto-registers DCF schemas:

```sh
# Install all 7 infra tools (dcf dam desk dial door draw deck)
curl -fsSL https://17robots.github.io/install.sh | bash

# Or install only specific tools / custom directory (also supports dyn and dna)
curl -fsSL https://17robots.github.io/install.sh | bash -s -- dam desk
curl -fsSL https://17robots.github.io/install.sh | bash -s -- --all
curl -fsSL https://17robots.github.io/install.sh | bash -s -- --dir /usr/local/bin dam
```

*(Inspect [install.sh](https://17robots.github.io/install.sh) first or pass `--dry-run` to preview.)*

### Install with `mise` (Pinned & SLSA-Verified)

Install the complete DCF + infrastructure toolchain in one command:

```sh
mise use -g \
  github:17robots/dcf \
  github:17robots/draw \
  github:17robots/dam \
  github:17robots/desk \
  github:17robots/dial \
  github:17robots/door \
  github:17robots/deck
```

Or pick only the individual tool you want to adopt first:

```sh
mise use -g github:17robots/dcf
mise use -g github:17robots/dam
```

### Direct Download (No `mise` Required)

Every infrastructure release publishes `SHA256SUMS.txt`, an Ed25519 signature (`SHA256SUMS.txt.minisig`), and GitHub SLSA provenance. To install any tool directly (example: `dam` on Linux `x86_64`; swap `linux-x86_64` for `linux-aarch64` or `macos-aarch64`):

```sh
TOOL=dam
ARCH=linux-x86_64 # or linux-aarch64 / macos-aarch64
BASE="https://github.com/17robots/${TOOL}/releases/latest/download"

curl -fsSLO "${BASE}/SHA256SUMS.txt"
curl -fsSLO "${BASE}/SHA256SUMS.txt.minisig"
minisign -Vm SHA256SUMS.txt -P RWRKdZ5kBBYIE4uzvPmLWJJbB97SPP7NxGiTYpUy3BJaouSl7H5vx/ix
TARBALL=$(awk -v a="${ARCH}.tar.gz" '{f=$2; sub(/^\*/, "", f); if (f ~ a"$") {print f; exit}}' SHA256SUMS.txt)
curl -fsSLO "${BASE}/${TARBALL}"
sha256sum -c --ignore-missing SHA256SUMS.txt
tar -xzf "${TARBALL}"
mkdir -p ~/.local/bin
install -m 0755 "${TARBALL%.tar.gz}"/bin/* ~/.local/bin/
~/.local/bin/"${TOOL}" -V
```

*(On macOS, replace `sha256sum -c --ignore-missing` with `shasum -a 256 -c --ignore-missing`. Optional: verify GitHub build provenance with `gh attestation verify "${TARBALL}" -R "17robots/${TOOL}" --signer-workflow 17robots/kit/.github/workflows/release.yml` — see [Verification](verification.md).)*

---

## Install DNA & Apps

### DNA Modal Editor (Preview)

Install [DNA](https://17robots.github.io/dna/) via Homebrew, `install.sh`, or `mise` (Linux `x86_64` glibc 2.39+ and macOS Apple Silicon):

```sh
# Homebrew (recommended)
brew install 17robots/tap/dna

# Or via install.sh
curl -fsSL https://17robots.github.io/install.sh | bash -s -- dna

# Or via mise (pinned preview)
mise use -g 'github:17robots/dna[prerelease=true,strip_components=1,bin_path=.]@0.1.0-preview.63'
```

### Trackr *(Private Preview)*

[Trackr](apps.md#trackr) is currently developed in a **private repository** and does not have public release binaries yet. Watch [17robots](https://github.com/17robots) or the [Notes](../notes/) feed for public release announcements.

---

## Enable DCF LSP Autocomplete

Every 17robots tool embeds its own DCF schemas. `install.sh` runs `<tool> schemas` automatically; if you installed via Homebrew or `mise`, run it once to register schemas for `dcf lsp`:

```sh
draw schemas
dam schemas
desk schemas
dial schemas
door schemas
deck schemas
```

*(If you installed DNA, run `dna schemas` as well for `//@schema $dna/config`.)*

Then start any configuration file with a schema directive:

```dcf
//@schema $dam/stack
//@schema $desk/cluster
//@schema $draw/recipe
//@schema $door/config
//@schema $deck/deck
```

*(Legacy `//@schema $deck/deck.schema.dcf` remains accepted for backward compatibility.)*

`dcf lsp` immediately validates field names, types, units (`512MiB`, `30s`), and enum values directly in your editor.

## Editor Support

For **Dyn** + **DCF** highlighting, LSP wiring, and queries across **VS Code**, **Zed**, **Helix**, **Neovim**, and **Sublime Text**, see **[17robots/dyn-editors](https://github.com/17robots/dyn-editors)**.

### One-Command VS Code Install (`.dcf` Highlighting + LSP)

Every `dcf` release ships a prebuilt `.vsix` extension right alongside the binaries under `/releases/latest/download/`:

```sh
VSIX=$(curl -fsSL https://github.com/17robots/dcf/releases/latest/download/SHA256SUMS.txt | awk '{f=$2; sub(/^\*/, "", f); if (f ~ /\.vsix$/) {print f; exit}}')
curl -fsSLO "https://github.com/17robots/dcf/releases/latest/download/${VSIX}"
code --install-extension "${VSIX}"
```

Canonical Tree-sitter grammars are maintained separately:

- [17robots/tree-sitter-dyn](https://github.com/17robots/tree-sitter-dyn) — Dyn language grammar and highlight queries
- [17robots/tree-sitter-dcf](https://github.com/17robots/tree-sitter-dcf) — DCF configuration grammar and schema queries

## Coming From Existing Tools?

Try 17robots on a repo you already have in under a minute:

| Coming from… | First command | What it does |
| :--- | :--- | :--- |
| **Terraform / OpenTofu** | `dam convert . --out stack.dcf` | Converts `.tf` configs into typed DCF (+ `dam state import-tfstate` for live state) |
| **Docker Compose / K8s / Helm** | `desk import compose.yml -o cluster.dcf` | Converts Compose, K8s YAML, or `--helm CHART` into a Desk manifest |
| **Vault / Doppler / SOPS** | `dial server --dev` | Vault Transit-compatible KMS, `dial run`, and in-place `dial encrypt` |
| **Bastion / VPN / Twingate** | `door init door.dcf && door server --dev` | Audited browser app launcher (`/app/<target>`), CLI tunnels & JIT approvals |
| **Makefile / justfile / Spacelift** | `deck init && deck list` | Same `deck.dcf` runs locally and as a gated pipeline server |

## Shell Tab Completions & Setup Diagnostics

Every tool generates `bash`, `zsh`, and `fish` completions (including dynamic `deck.dcf` recipe names in `deck`):

```sh
# bash (~/.bashrc)
for t in dcf dam desk dial door draw deck; do eval "$($t completions bash 2>/dev/null)"; done

# zsh (~/.zshrc) — ensure compinit is loaded before registering completions
autoload -Uz compinit && compinit
for t in dcf dam desk dial door draw deck; do eval "$($t completions zsh 2>/dev/null)"; done

# fish (~/.config/fish/config.fish)
for t in dcf dam desk dial door draw deck; $t completions fish 2>/dev/null | source; end
```

### Verify Your Environment with `<tool> doctor`

Run `<tool> doctor` to check binary installation, PATH, DCF schemas, and host prerequisites in one shot:

```sh
dam doctor
desk doctor
dial doctor
door doctor
draw doctor
deck doctor
```

## Starter Example Repo

Clone **[17robots/starter-stack](https://github.com/17robots/starter-stack)** for a locked, CI-tested walkthrough that starts with a single `deck.dcf` (`stages/01-deck/`) and builds up step by step through `draw`, `desk`, `dial`, `door`, and `dam`.

## Self-Updating Tools

Tools built with `kit` include a built-in, signature-verifying updater:

```sh
dam self-update
desk self-update
deck self-update
```

Each binary checks the Ed25519 signature of `SHA256SUMS.txt` against the embedded 17robots release public key before trusting or replacing itself.
