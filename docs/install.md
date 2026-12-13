# Install & Editors

> **Platform support & `0.x` status:** Prebuilt signed binaries are published for **Linux (`x86_64`, `aarch64`, glibc 2.34+)** and **Apple Silicon macOS (`aarch64`)**. Windows and Intel macOS binaries are not published yet. All tools are `0.x` — actively developed, heavily tested, and ready for homelabs, dev, and early adopters.

The fastest way to install any 17robots binary is **[mise](https://mise.jdx.dev)**, which downloads official GitHub Release archives and verifies GitHub build provenance attestations automatically. If you prefer not to use `mise`, see [Direct Download](#direct-download-no-mise-required) below.

## Install the Infrastructure Stack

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

## Direct Download (No `mise` Required)

Every release publishes `SHA256SUMS.txt`, an Ed25519 signature (`SHA256SUMS.txt.minisig`), and GitHub SLSA provenance. To install any tool directly without `mise` (example: `dam` on Linux `x86_64`; swap `linux-x86_64` for `linux-aarch64` or `macos-aarch64`):

```sh
TOOL=dam
ARCH=linux-x86_64 # or linux-aarch64 / macos-aarch64
BASE="https://github.com/17robots/${TOOL}/releases/latest/download"

curl -fsSLO "${BASE}/SHA256SUMS.txt"
TARBALL=$(awk -v a="${ARCH}.tar.gz" '$2 ~ a"$" {print $2; exit}' SHA256SUMS.txt)
curl -fsSLO "${BASE}/${TARBALL}"
sha256sum -c --ignore-missing SHA256SUMS.txt
tar -xzf "${TARBALL}"
mkdir -p ~/.local/bin
install -m 0755 "${TARBALL%.tar.gz}"/bin/* ~/.local/bin/
~/.local/bin/"${TOOL}" -V
```

*(On macOS, replace `sha256sum -c --ignore-missing` with `shasum -a 256 -c --ignore-missing`. Optional: verify GitHub build provenance with `gh attestation verify "${TARBALL}" -R "17robots/${TOOL}" --signer-workflow 17robots/kit/.github/workflows/release.yml`, or check `SHA256SUMS.txt.minisig` with `minisign` — see [Verification](verification.md).)*

## Install Dyn & Apps

Install the Dyn compiler preview, Trackr, or the DNA modal editor:

```sh
# Dyn compiler & SDK (prerelease)
mise use -g 'github:17robots/dyn[prerelease=true]'

# Trackr CLI, server & desktop app
mise use -g github:17robots/trackr

# DNA native modal editor (Linux x86-64 preview)
mise use -g 'github:17robots/dna[prerelease=true,strip_components=1,bin_path=.]@0.1.0-preview.34'
```

## Enable DCF LSP Autocomplete

Every 17robots tool embeds its own DCF schemas. Run `<tool> schemas` once to register them for `dcf lsp`:

```sh
draw schemas
dam schemas
desk schemas
door schemas
deck schemas
```

Then start any configuration file with a schema directive:

```dcf
//@schema $dam/stack
//@schema $desk/cluster
//@schema $draw/recipe
//@schema $door/config
//@schema $deck/deck.schema.dcf
```

`dcf lsp` immediately validates field names, types, units (`512MiB`, `30s`), and enum values directly in your editor.

## Editor Support

Install syntax highlighting and LSP configuration for **VS Code**, **Zed**, **Helix**, **Neovim**, and **Sublime Text** from [17robots/dyn-editors](https://github.com/17robots/dyn-editors).

Canonical Tree-sitter grammars are maintained separately:

- [17robots/tree-sitter-dyn](https://github.com/17robots/tree-sitter-dyn) — Dyn language grammar and highlight queries
- [17robots/tree-sitter-dcf](https://github.com/17robots/tree-sitter-dcf) — DCF configuration grammar and schema queries

## Shell Tab Completions

Every tool generates `bash`, `zsh`, and `fish` completions (including dynamic `deck.dcf` recipe names in `deck`):

```sh
# bash (~/.bashrc) or zsh (~/.zshrc)
for t in dam desk dial door draw deck; do eval "$($t completions bash)"; done

# fish (~/.config/fish/config.fish)
for t in dam desk dial door draw deck; $t completions fish | source; end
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
