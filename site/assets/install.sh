#!/usr/bin/env bash
# Verified installer for the 17robots suite (no mise or sudo required).
# Downloads official GitHub Release tarballs, verifies Ed25519 minisign signatures
# (against 17robots/kit's pinned release key 13081604649E754A) and SHA-256 checksums,
# and installs binaries into ~/.local/bin (or --dir).
#
# Usage:
#   curl -fsSL https://17robots.github.io/install.sh | bash
#   curl -fsSL https://17robots.github.io/install.sh | bash -s -- dyn dcf
#   curl -fsSL https://17robots.github.io/install.sh | bash -s -- dam desk dna
#   ./install.sh --all --dry-run
#   ./install.sh --dir /usr/local/bin dam
set -euo pipefail

INFRA_TOOLS=(dcf dam desk dial door draw deck)
ALL_TOOLS=(dcf dam desk dial door draw deck dna dyn)
INSTALL_DIR="${INSTALL_DIR:-${HOME}/.local/bin}"
OPT_DIR="${OPT_DIR:-${HOME}/.local/opt}"
DRY_RUN=0
TOOLS=()

usage() {
  cat <<'EOF'
Usage: install.sh [--dir DIR] [--opt-dir DIR] [--all] [--dry-run] [tool...]

Installs verified 17robots binaries from official GitHub Releases.
When no tools are listed, installs the 7 infra suite tools:
  dcf dam desk dial door draw deck

Supported tools:
  dcf dam desk dial door draw deck dna dyn

Options:
  --dir DIR      Target bin directory (default: ~/.local/bin)
  --opt-dir DIR  Prefix for bundled SDK/app directories (dyn, dna; default: ~/.local/opt)
  --all          Install all 9 tools (infra suite + dyn + dna)
  --dry-run      Print resolved URLs and target paths without downloading
  -h, --help     Show this help

Environment:
  ROBOTS17_INSECURE_SKIP_SIGNATURE=1  Skip Ed25519 signature check (emergencies only)
EOF
}

INSTALL_ALL=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir)
      [[ $# -ge 2 ]] || { echo "error: --dir requires a path" >&2; exit 2; }
      INSTALL_DIR="$2"
      shift 2
      ;;
    --dir=*)
      INSTALL_DIR="${1#--dir=}"
      [[ -n "$INSTALL_DIR" ]] || { echo "error: --dir requires a path" >&2; exit 2; }
      shift
      ;;
    --opt-dir)
      [[ $# -ge 2 ]] || { echo "error: --opt-dir requires a path" >&2; exit 2; }
      OPT_DIR="$2"
      shift 2
      ;;
    --opt-dir=*)
      OPT_DIR="${1#--opt-dir=}"
      [[ -n "$OPT_DIR" ]] || { echo "error: --opt-dir requires a path" >&2; exit 2; }
      shift
      ;;
    --all)
      INSTALL_ALL=1
      TOOLS+=("${ALL_TOOLS[@]}")
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do
        TOOLS+=("$1")
        shift
      done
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
  TOOLS=("${INFRA_TOOLS[@]}")
fi

# Deduplicate while preserving order.
DEDUP_TOOLS=()
for t in "${TOOLS[@]}"; do
  case "$t" in
    dcf|dam|desk|dial|door|draw|deck|dna|dyn) ;;
    *) echo "error: unknown tool '$t' (expected: ${ALL_TOOLS[*]})" >&2; exit 2 ;;
  esac
  seen=0
  for existing in "${DEDUP_TOOLS[@]}"; do
    if [[ "$existing" == "$t" ]]; then seen=1; break; fi
  done
  [[ "$seen" -eq 0 ]] && DEDUP_TOOLS+=("$t")
done
TOOLS=("${DEDUP_TOOLS[@]}")

OS=$(uname -s)
MACHINE=$(uname -m)
case "${OS}/${MACHINE}" in
  Linux/x86_64|Linux/amd64)    ARCH="linux-x86_64" ;;
  Linux/aarch64|Linux/arm64)   ARCH="linux-aarch64" ;;
  Darwin/arm64|Darwin/aarch64) ARCH="macos-aarch64" ;;
  *)
    echo "error: unsupported platform ${OS}/${MACHINE} (prebuilt binaries: linux-x86_64, linux-aarch64, macos-aarch64)" >&2
    exit 1
    ;;
esac

# >>> kit install_verify.sh
# Release check for the tools' install.sh scripts, which carry a verbatim copy of this
# block (everything between the >>> and <<< lines). Edit it in kit
# (dyn/kit/scripts/install_verify.sh) and copy it out again; keep KIT_RELEASE_KEYS equal to
# kit's release_keys.txt (kit's tests check both).
#
# kit_verify_release DIR BASE_URL REPO TAG MIN_SIGNED ASSET
#   With DIR/ASSET downloaded from BASE_URL: downloads SHA256SUMS.txt and
#   SHA256SUMS.txt.minisig into DIR, checks the signature with minisign or OpenSSL 3
#   (whichever is installed), then checks DIR/ASSET against SHA256SUMS.txt.
#   - A signature that is there must verify against KIT_RELEASE_KEYS and name REPO@TAG.
#   - A release at or after MIN_SIGNED without a signature is refused; an older one is
#     checked against SHA256SUMS.txt only.
#   - With neither minisign nor OpenSSL 3 (a stock Mac has only LibreSSL, which cannot
#     check these signatures), a release at or after MIN_SIGNED is refused with a hint to
#     install minisign; an older one is checked against SHA256SUMS.txt only, with a warning.
#   - Only prehashed (ED) signatures are accepted; legacy (Ed) ones are refused.
#   - ROBOTS17_INSECURE_SKIP_SIGNATURE=1 skips the signature check (emergencies only).
#   Returns non-zero, with a message on stderr, when the release must not be installed.

# Ed25519 keys trusted to sign releases (minisign public keys; kit's release_keys.txt).
KIT_RELEASE_KEYS=(
  "RWRKdZ5kBBYIE4uzvPmLWJJbB97SPP7NxGiTYpUy3BJaouSl7H5vx/ix" # key 13081604649E754A
)

# kit_version_ge A B: whether dotted version A >= B.
kit_version_ge() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    n = split(a, x, "."); m = split(b, y, "."); k = (n > m) ? n : m
    for (i = 1; i <= k; i++) { p = x[i] + 0; q = y[i] + 0; if (p > q) exit 0; if (p < q) exit 1 }
    exit 0 }'
}

kit_hex() { od -An -tx1 -v | tr -d ' \n'; }

# A key id as minisign shows it: the 8 bytes little-endian, upper-case hex.
kit_display_id() { awk '{ s = ""; for (i = length($0) - 1; i >= 1; i -= 2) s = s substr($0, i, 2); print toupper(s) }'; }

kit_names_release() {
  case "$(printf '\t%s\t' "$1")" in
    *$'\t'"release:$2"$'\t'*) return 0 ;;
    *) return 1 ;;
  esac
}

kit_openssl3() {
  case "$(openssl version 2>/dev/null)" in
    "OpenSSL "[3-9].* | "OpenSSL "[1-9][0-9].*) printf '' | openssl dgst -blake2b512 >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

# kit_verify_signature WORK SUMS SIG RELEASE: 0 verified (sets KIT_SIGNED_BY), 1 refused,
# 2 no tool to check it with.
KIT_SIGNED_BY=""
kit_verify_signature() {
  local work="$1" sums="$2" sig="$3" release="$4" key comment line id found=""
  if minisign -v >/dev/null 2>&1; then
    for key in "${KIT_RELEASE_KEYS[@]}"; do
      # -H: only prehashed signatures.
      if comment="$(minisign -H -Q -Vm "$sums" -x "$sig" -P "$key" 2>/dev/null)"; then
        if ! kit_names_release "$comment" "$release"; then
          echo "SHA256SUMS.txt.minisig is not for $release (trusted comment: $comment)" >&2
          return 1
        fi
        if printf '%s' "$key" | openssl base64 -d -A > "$work/key.raw" 2>/dev/null; then
          KIT_SIGNED_BY="$(head -c 10 "$work/key.raw" | tail -c 8 | kit_hex | kit_display_id)"
        else
          KIT_SIGNED_BY=""
        fi
        KIT_SIGNED_BY="${KIT_SIGNED_BY:-$key} (minisign)"
        return 0
      fi
    done
    echo "SHA256SUMS.txt.minisig does not verify against any trusted release key" >&2
    return 1
  fi
  kit_openssl3 || return 2
  sed -n 2p "$sig" | tr -d '\r\n' | openssl base64 -d -A > "$work/sig.raw" 2>/dev/null
  if [ "$(wc -c < "$work/sig.raw" | tr -d ' ')" != 74 ]; then
    echo "SHA256SUMS.txt.minisig is malformed" >&2
    return 1
  fi
  id="$(head -c 10 "$work/sig.raw" | tail -c 8 | kit_hex)"
  tail -c 64 "$work/sig.raw" > "$work/sig.bin"
  for key in "${KIT_RELEASE_KEYS[@]}"; do
    printf '%s' "$key" | openssl base64 -d -A > "$work/key.raw" 2>/dev/null || continue
    [ "$(wc -c < "$work/key.raw" | tr -d ' ')" = 42 ] || continue
    [ "$(head -c 10 "$work/key.raw" | tail -c 8 | kit_hex)" = "$id" ] || continue
    # An Ed25519 SubjectPublicKeyInfo: a fixed 12-byte prefix and the 32-byte key.
    { printf '\060\052\060\005\006\003\053\145\160\003\041\000'; tail -c 32 "$work/key.raw"; } > "$work/key.der"
    found=1
    break
  done
  if [ -z "$found" ]; then
    echo "SHA256SUMS.txt.minisig is signed by key $(printf '%s' "$id" | kit_display_id), which this script does not trust" >&2
    return 1
  fi
  case "$(head -c 2 "$work/sig.raw")" in
    ED) openssl dgst -blake2b512 -binary "$sums" > "$work/msg" ;;
    Ed) echo "SHA256SUMS.txt.minisig is a legacy (not prehashed) signature; refusing it" >&2; return 1 ;;
    *) echo "SHA256SUMS.txt.minisig: unsupported algorithm" >&2; return 1 ;;
  esac
  if ! openssl pkeyutl -verify -pubin -keyform DER -inkey "$work/key.der" -rawin \
    -in "$work/msg" -sigfile "$work/sig.bin" >/dev/null 2>&1; then
    echo "SHA256SUMS.txt.minisig does not match SHA256SUMS.txt" >&2
    return 1
  fi
  line="$(sed -n 3p "$sig" | tr -d '\r')"
  comment="${line#trusted comment: }"
  sed -n 4p "$sig" | tr -d '\r\n' | openssl base64 -d -A > "$work/global.bin" 2>/dev/null
  { cat "$work/sig.bin"; printf '%s' "$comment"; } > "$work/global.msg"
  if [ "$comment" = "$line" ] || ! openssl pkeyutl -verify -pubin -keyform DER -inkey "$work/key.der" \
    -rawin -in "$work/global.msg" -sigfile "$work/global.bin" >/dev/null 2>&1; then
    echo "SHA256SUMS.txt.minisig: the trusted comment signature does not match" >&2
    return 1
  fi
  if ! kit_names_release "$comment" "$release"; then
    echo "SHA256SUMS.txt.minisig is not for $release (trusted comment: $comment)" >&2
    return 1
  fi
  KIT_SIGNED_BY="$(printf '%s' "$id" | kit_display_id) (OpenSSL)"
  return 0
}

kit_verify_release() {
  local dir="$1" base="$2" repo="$3" tag="$4" min="$5" asset="$6"
  local release="$repo@$tag" rc=0 want got
  if ! curl -fsSL "$base/SHA256SUMS.txt" -o "$dir/SHA256SUMS.txt"; then
    echo "download failed: $base/SHA256SUMS.txt" >&2
    return 1
  fi
  if [ "${ROBOTS17_INSECURE_SKIP_SIGNATURE:-}" = 1 ]; then
    echo "WARNING: ROBOTS17_INSECURE_SKIP_SIGNATURE=1 is set: NOT checking the signature of $release" >&2
  elif curl -fsSL "$base/SHA256SUMS.txt.minisig" -o "$dir/SHA256SUMS.txt.minisig" 2>/dev/null; then
    kit_verify_signature "$dir" "$dir/SHA256SUMS.txt" "$dir/SHA256SUMS.txt.minisig" "$release" || rc=$?
    case "$rc" in
      0) echo "SHA256SUMS.txt: good signature by release key $KIT_SIGNED_BY" ;;
      2)
        if kit_version_ge "${tag#v}" "$min"; then
          echo "refusing $release: its SHA256SUMS.txt is signed, but neither minisign nor OpenSSL 3 is" >&2
          echo "installed to check the signature (LibreSSL, as macOS ships, cannot). Install minisign" >&2
          echo "(brew install minisign, apt install minisign) and run this again, or set" >&2
          echo "ROBOTS17_INSECURE_SKIP_SIGNATURE=1 to install without checking it, at your own risk." >&2
          return 1
        fi
        echo "WARNING: neither minisign nor OpenSSL 3 is installed, so the signature of SHA256SUMS.txt" >&2
        echo "WARNING: cannot be checked; checking the archive's SHA-256 only." >&2
        ;;
      *)
        echo "refusing $release (ROBOTS17_INSECURE_SKIP_SIGNATURE=1 overrides this, at your own risk)" >&2
        return 1
        ;;
    esac
  elif kit_version_ge "${tag#v}" "$min"; then
    echo "refusing $release: it has no SHA256SUMS.txt.minisig, and releases from $min on are signed" >&2
    echo "(ROBOTS17_INSECURE_SKIP_SIGNATURE=1 overrides this, at your own risk)" >&2
    return 1
  else
    echo "note: $release predates signed releases ($min); checking SHA-256 only" >&2
  fi
  want="$(awk -v f="$asset" '$2 == f || $2 == "*" f { print $1; exit }' "$dir/SHA256SUMS.txt")"
  if [ -z "$want" ]; then
    echo "$asset is missing from SHA256SUMS.txt" >&2
    return 1
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    got="$(sha256sum "$dir/$asset" | awk '{ print $1 }')"
  elif command -v shasum >/dev/null 2>&1; then
    got="$(shasum -a 256 "$dir/$asset" | awk '{ print $1 }')"
  else
    got="$(openssl dgst -sha256 -r "$dir/$asset" | awk '{ print $1 }')"
  fi
  if [ "$got" != "$want" ]; then
    echo "checksum mismatch for $asset: got $got, want $want" >&2
    return 1
  fi
}
# <<< kit install_verify.sh

resolve_tag() {
  local tool="$1" url="" json="" token="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
  local -a api_headers=(-H "Accept: application/vnd.github+json")
  if [[ -n "$token" ]]; then
    api_headers+=(-H "Authorization: Bearer ${token}")
  fi
  case "$tool" in
    dyn|dna)
      json="$(curl -fsSL --proto '=https' --tlsv1.2 "${api_headers[@]}" \
        "https://api.github.com/repos/17robots/${tool}/releases?per_page=10")"
      awk '
        {
          s = $0
          while (match(s, /"tag_name"[[:space:]]*:[[:space:]]*"[^"]+"/)) {
            tag = substr(s, RSTART, RLENGTH)
            sub(/.*"tag_name"[[:space:]]*:[[:space:]]*"/, "", tag)
            sub(/"$/, "", tag)
            after = substr(s, RSTART + RLENGTH)
            if (after ~ /"draft"[[:space:]]*:[[:space:]]*true/) {
              next_tag = index(after, "\"tag_name\"")
              draft_pos = index(after, "\"draft\"")
              if (draft_pos > 0 && (next_tag == 0 || draft_pos < next_tag)) {
                s = after
                continue
              }
            }
            print tag
            exit
          }
        }
      ' <<<"$json"
      ;;
    *)
      url="$(curl -fsSLI --proto '=https' --tlsv1.2 -o /dev/null -w '%{url_effective}' \
        "https://github.com/17robots/${tool}/releases/latest")"
      printf '%s\n' "${url##*/}"
      ;;
  esac
}

verify_dyn_checksums() {
  local dir="$1" base="$2" tag="$3" asset="$4"
  local release="17robots/dyn@${tag}" sums_file="$dir/SHA256SUMS" rc=0 want got

  if [[ -f "$dir/SHA256SUMS.txt" ]]; then
    kit_verify_release "$dir" "$base" "17robots/dyn" "$tag" "999.0.0" "$asset"
    return $?
  fi

  if [[ ! -f "$sums_file" ]]; then
    if ! curl -fsSL --proto '=https' --tlsv1.2 "${base}/SHA256SUMS" -o "$sums_file"; then
      echo "download failed: ${base}/SHA256SUMS" >&2
      return 1
    fi
  fi

  if [ "${ROBOTS17_INSECURE_SKIP_SIGNATURE:-}" = 1 ]; then
    echo "WARNING: ROBOTS17_INSECURE_SKIP_SIGNATURE=1 is set: NOT checking signature of $release" >&2
  elif curl -fsSL --proto '=https' --tlsv1.2 "${base}/SHA256SUMS.minisig" -o "$dir/SHA256SUMS.minisig" 2>/dev/null; then
    kit_verify_signature "$dir" "$sums_file" "$dir/SHA256SUMS.minisig" "$release" || rc=$?
    case "$rc" in
      0) echo "SHA256SUMS: good signature by release key $KIT_SIGNED_BY" ;;
      2)
        echo "WARNING: neither minisign nor OpenSSL 3 is installed; checking SHA-256 only." >&2
        ;;
      *)
        echo "refusing $release (ROBOTS17_INSECURE_SKIP_SIGNATURE=1 overrides this, at your own risk)" >&2
        return 1
        ;;
    esac
  else
    echo "note: $release has no SHA256SUMS.minisig yet; checking SHA-256 only" >&2
  fi

  want="$(awk -v f="$asset" '{ p = $2; sub(/^\*/, "", p); if (p == f || p == "public/" f) { print tolower($1); exit } }' "$sums_file")"
  if [ -z "$want" ]; then
    echo "$asset is missing from SHA256SUMS" >&2
    return 1
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    got="$(sha256sum "$dir/$asset" | awk '{ print tolower($1) }')"
  elif command -v shasum >/dev/null 2>&1; then
    got="$(shasum -a 256 "$dir/$asset" | awk '{ print tolower($1) }')"
  else
    got="$(openssl dgst -sha256 -r "$dir/$asset" | awk '{ print tolower($1) }')"
  fi
  if [ "$got" != "$want" ]; then
    echo "checksum mismatch for $asset: got $got, want $want" >&2
    return 1
  fi
}

replace_dir() {
  local src="$1" dst="$2" parent stage="" backup=""
  parent="$(dirname "$dst")"
  mkdir -p "$parent"
  # Stage inside the destination's parent directory so mv is an atomic same-filesystem rename.
  stage="$(mktemp -d "${parent}/.$(basename "$dst")-new.XXXXXX")"
  if ! cp -a "${src}/." "$stage/"; then
    rm -rf "$stage"
    return 1
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    backup="$(mktemp -d "${parent}/.$(basename "$dst")-backup.XXXXXX")"
    mv "$dst" "${backup}/prev"
  fi
  if ! mv "$stage" "$dst"; then
    rm -rf "$stage"
    if [[ -n "$backup" && ( -e "${backup}/prev" || -L "${backup}/prev" ) ]]; then
      rm -rf "$dst"
      mv "${backup}/prev" "$dst"
      rm -rf "$backup"
    fi
    return 1
  fi
  if [[ -n "$backup" && -e "$backup" ]]; then
    rm -rf "$backup"
  fi
}

TMP=$(mktemp -d "${TMPDIR:-/tmp}/17robots-install.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

# Validate platform compatibility before downloading anything.
COMPAT_TOOLS=()
for tool in "${TOOLS[@]}"; do
  if [[ ( "$tool" == "dyn" || "$tool" == "dna" ) && "$ARCH" == "linux-aarch64" ]]; then
    if [[ "$INSTALL_ALL" -eq 1 ]]; then
      echo "note: skipping ${tool} on linux-aarch64 (prebuilt archives: linux-x86_64, macos-aarch64)" >&2
      continue
    fi
    echo "error: ${tool} does not publish prebuilt linux-aarch64 archives yet (supported: linux-x86_64, macos-aarch64)" >&2
    exit 1
  fi
  COMPAT_TOOLS+=("$tool")
done
TOOLS=("${COMPAT_TOOLS[@]}")

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$INSTALL_DIR" "$OPT_DIR"
  INSTALL_DIR="$(cd "$INSTALL_DIR" && pwd)"
  OPT_DIR="$(cd "$OPT_DIR" && pwd)"
fi

for tool in "${TOOLS[@]}"; do
  if [[ "$DRY_RUN" -eq 1 ]]; then
    case "$tool" in
      dyn)
        printf 'would install %-5s (%s) from github:17robots/dyn -> %s/dyn (symlink %s/dyn)\n' "$tool" "$ARCH" "$OPT_DIR" "$INSTALL_DIR"
        ;;
      dna)
        printf 'would install %-5s (%s) from github:17robots/dna -> %s/dna (symlink %s/dna)\n' "$tool" "$ARCH" "$OPT_DIR" "$INSTALL_DIR"
        ;;
      *)
        printf 'would install %-5s (%s) from https://github.com/17robots/%s/releases/latest -> %s\n' "$tool" "$ARCH" "$tool" "$INSTALL_DIR"
        ;;
    esac
    continue
  fi

  tag="$(resolve_tag "$tool")"
  if [[ -z "$tag" || "$tag" == "latest" || "$tag" == "releases" || ! "$tag" =~ ^v[0-9] ]]; then
    echo "error: could not resolve latest release tag for ${tool} (got '${tag}')" >&2
    exit 1
  fi
  ver="${tag#v}"
  base="https://github.com/17robots/${tool}/releases/download/${tag}"
  work="${TMP}/${tool}"
  mkdir -p "$work"

  case "$tool" in
    dyn)
      # Resolve exact tarball filename from SHA256SUMS so glibc baseline changes never 404.
      dyn_sums=""
      if curl -fsSL --proto '=https' --tlsv1.2 "${base}/SHA256SUMS.txt" -o "${work}/SHA256SUMS.txt" 2>/dev/null; then
        dyn_sums="${work}/SHA256SUMS.txt"
      else
        curl -fsSL --proto '=https' --tlsv1.2 "${base}/SHA256SUMS" -o "${work}/SHA256SUMS"
        dyn_sums="${work}/SHA256SUMS"
      fi
      if [[ "$ARCH" == "linux-x86_64" ]]; then
        tarball="$(awk '{f=$2; sub(/^\*/, "", f); sub(/^.*\//, "", f); if (f ~ /^dyn-.*linux-x86_64(-glibc[0-9.]+)?\.tar\.gz$/) {print f; exit}}' "$dyn_sums")"
      else
        tarball="$(awk '{f=$2; sub(/^\*/, "", f); sub(/^.*\//, "", f); if (f ~ /^dyn-.*macos-aarch64\.tar\.gz$/) {print f; exit}}' "$dyn_sums")"
      fi
      if [[ -z "$tarball" ]]; then
        echo "error: could not find ${ARCH} dyn tarball in ${tag} checksums" >&2
        exit 1
      fi
      echo "==> Downloading ${tarball} (${tag})..."
      curl -fsSL --proto '=https' --tlsv1.2 "${base}/${tarball}" -o "${work}/${tarball}"
      verify_dyn_checksums "$work" "$base" "$tag" "$tarball"
      mkdir -p "${work}/stage"
      tar -xzf "${work}/${tarball}" -C "${work}/stage"
      if [[ ! -x "${work}/stage/dyn-sdk/bin/dyn" ]]; then
        echo "error: archive ${tarball} does not contain dyn-sdk/bin/dyn" >&2
        exit 1
      fi
      replace_dir "${work}/stage/dyn-sdk" "${OPT_DIR}/dyn"
      ln -sf "${OPT_DIR}/dyn/bin/dyn" "${INSTALL_DIR}/dyn"
      ;;
    dna)
      tarball="dna-preview-${ARCH}.tar.gz"
      echo "==> Downloading ${tarball} (${tag})..."
      curl -fsSL --proto '=https' --tlsv1.2 "${base}/${tarball}" -o "${work}/${tarball}"
      kit_verify_release "$work" "$base" "17robots/dna" "$tag" "999.0.0" "$tarball"
      mkdir -p "${work}/stage"
      tar -xzf "${work}/${tarball}" -C "${work}/stage"
      if [[ ! -x "${work}/stage/dna-preview-${ARCH}/dna" ]]; then
        echo "error: archive ${tarball} does not contain dna-preview-${ARCH}/dna" >&2
        exit 1
      fi
      replace_dir "${work}/stage/dna-preview-${ARCH}" "${OPT_DIR}/dna"
      ln -sf "${OPT_DIR}/dna/dna" "${INSTALL_DIR}/dna"
      ;;
    dcf)
      tarball="dcf-${ver}-${ARCH}.tar.gz"
      echo "==> Downloading ${tarball} (${tag})..."
      curl -fsSL --proto '=https' --tlsv1.2 "${base}/${tarball}" -o "${work}/${tarball}"
      kit_verify_release "$work" "$base" "17robots/dcf" "$tag" "999.0.0" "$tarball"
      tar -xzf "${work}/${tarball}" -C "$work"
      if [[ ! -d "${work}/${tarball%.tar.gz}/bin" ]]; then
        echo "error: archive ${tarball} does not contain bin/" >&2
        exit 1
      fi
      install -m 0755 "${work}/${tarball%.tar.gz}"/bin/* "${INSTALL_DIR}/"
      ;;
    *)
      tarball="${tool}-${ver}-${ARCH}.tar.gz"
      echo "==> Downloading ${tarball} (${tag})..."
      curl -fsSL --proto '=https' --tlsv1.2 "${base}/${tarball}" -o "${work}/${tarball}"
      # Require Ed25519 signature verification on all signed infra releases.
      kit_verify_release "$work" "$base" "17robots/${tool}" "$tag" "0.0.0" "$tarball"
      tar -xzf "${work}/${tarball}" -C "$work"
      if [[ ! -d "${work}/${tarball%.tar.gz}/bin" ]]; then
        echo "error: archive ${tarball} does not contain bin/" >&2
        exit 1
      fi
      install -m 0755 "${work}/${tarball%.tar.gz}"/bin/* "${INSTALL_DIR}/"
      ;;
  esac
done

if [[ "$DRY_RUN" -eq 0 ]]; then
  # Best-effort registration of embedded DCF schemas for `dcf lsp`.
  registered=()
  for tool in "${TOOLS[@]}"; do
    case "$tool" in
      dam|desk|dial|door|draw|deck|dna)
        if [[ -x "${INSTALL_DIR}/${tool}" ]] && "${INSTALL_DIR}/${tool}" schemas >/dev/null 2>&1; then
          registered+=("$tool")
        fi
        ;;
    esac
  done

  echo ""
  echo "Installed ${TOOLS[*]} into ${INSTALL_DIR}"
  case ":${PATH}:" in
    *":${INSTALL_DIR}:"*) ;;
    *) echo "Add to your PATH: export PATH=\"${INSTALL_DIR}:\$PATH\"" ;;
  esac
  if [[ ${#registered[@]} -gt 0 ]]; then
    echo "Registered DCF editor schemas for: ${registered[*]}"
  else
    echo "Register DCF editor schemas: for t in dam desk dial door draw deck; do \$t schemas >/dev/null 2>&1 || true; done"
  fi
  echo "Enable shell completions:"
  echo "  bash: for t in dcf dam desk dial door draw deck; do eval \"\$(\$t completions bash 2>/dev/null)\"; done"
  echo "  zsh:  autoload -Uz compinit && compinit; for t in dcf dam desk dial door draw deck; do eval \"\$(\$t completions zsh 2>/dev/null)\"; done"
  echo "  fish: for t in dcf dam desk dial door draw deck; \$t completions fish 2>/dev/null | source; end"
  echo "Verify setup: run '<tool> doctor' (e.g. dam doctor, desk doctor, deck doctor)"
fi
