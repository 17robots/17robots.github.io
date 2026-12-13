#!/usr/bin/env bash
# Verified installer for the 17robots infrastructure suite (no mise or sudo required).
# Downloads official GitHub Release tarballs, verifies SHA256SUMS.txt on every archive,
# and installs binaries (including dam-provider-*) into ~/.local/bin (or --dir).
#
# Usage:
#   curl -fsSL https://17robots.github.io/install.sh | bash
#   curl -fsSL https://17robots.github.io/install.sh | bash -s -- dam desk
#   ./install.sh --dir /usr/local/bin --dry-run
set -euo pipefail

ALL_TOOLS=(dcf dam desk dial door draw deck)
INSTALL_DIR="${INSTALL_DIR:-${HOME}/.local/bin}"
DRY_RUN=0
TOOLS=()

usage() {
  cat <<'EOF'
Usage: install.sh [--dir DIR] [--dry-run] [tool...]

Installs verified 17robots binaries from official GitHub Releases.
When no tools are listed, installs all 7: dcf dam desk dial door draw deck.

Options:
  --dir DIR   Target bin directory (default: ~/.local/bin)
  --dry-run   Print resolved URLs and target directory without downloading
  -h, --help  Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir)
      [[ $# -ge 2 ]] || { echo "error: --dir requires a path" >&2; exit 2; }
      INSTALL_DIR="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "error: unknown flag '$1'" >&2
      usage >&2
      exit 2
      ;;
    *)
      TOOLS+=("$1")
      shift
      ;;
  esac
done

if [[ ${#TOOLS[@]} -eq 0 ]]; then
  TOOLS=("${ALL_TOOLS[@]}")
fi

for t in "${TOOLS[@]}"; do
  case "$t" in
    dcf|dam|desk|dial|door|draw|deck) ;;
    *) echo "error: unknown tool '$t' (expected: ${ALL_TOOLS[*]})" >&2; exit 2 ;;
  esac
done

OS=$(uname -s)
MACHINE=$(uname -m)
case "${OS}/${MACHINE}" in
  Linux/x86_64|Linux/amd64)   ARCH="linux-x86_64" ;;
  Linux/aarch64|Linux/arm64)  ARCH="linux-aarch64" ;;
  Darwin/arm64|Darwin/aarch64) ARCH="macos-aarch64" ;;
  *)
    echo "error: unsupported platform ${OS}/${MACHINE} (prebuilt binaries: linux-x86_64, linux-aarch64, macos-aarch64)" >&2
    exit 1
    ;;
esac

verify_sha256() {
  local sums_file="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c --ignore-missing "$sums_file"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c --ignore-missing "$sums_file"
  else
    echo "error: need sha256sum or shasum to verify downloads" >&2
    exit 1
  fi
}

TMP=$(mktemp -d "${TMPDIR:-/tmp}/17robots-install.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$INSTALL_DIR"
fi

for tool in "${TOOLS[@]}"; do
  base="https://github.com/17robots/${tool}/releases/latest/download"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf 'would install %-5s (%s) from %s -> %s\n' "$tool" "$ARCH" "$base" "$INSTALL_DIR"
    continue
  fi

  work="${TMP}/${tool}"
  mkdir -p "$work"
  (
    cd "$work"
    curl -fsSLO "${base}/SHA256SUMS.txt"
    tarball=$(awk -v a="${ARCH}.tar.gz" '$2 ~ a"$" {print $2; exit}' SHA256SUMS.txt)
    if [[ -z "$tarball" ]]; then
      echo "error: no ${ARCH} tarball listed in ${tool}'s SHA256SUMS.txt" >&2
      exit 1
    fi
    echo "==> Downloading ${tarball}..."
    curl -fsSLO "${base}/${tarball}"
    verify_sha256 SHA256SUMS.txt
    tar -xzf "${tarball}"
    install -m 0755 "${tarball%.tar.gz}"/bin/* "${INSTALL_DIR}/"
  )
done

if [[ "$DRY_RUN" -eq 0 ]]; then
  echo ""
  echo "Installed ${TOOLS[*]} into ${INSTALL_DIR}"
  case ":${PATH}:" in
    *":${INSTALL_DIR}:"*) ;;
    *) echo "Add to your PATH: export PATH=\"${INSTALL_DIR}:\$PATH\"" ;;
  esac
  echo "Register DCF editor schemas: for t in dam desk door draw deck; do \$t schemas >/dev/null 2>&1 || true; done"
fi
