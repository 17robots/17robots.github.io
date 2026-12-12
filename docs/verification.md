# Release Verification

Every 17robots infrastructure release is built through the shared [17robots/kit](https://github.com/17robots/kit) release workflow and publishes four verification artifacts alongside each binary archive:

1. `SHA256SUMS.txt` — SHA-256 checksums for every release archive.
2. `SHA256SUMS.txt.minisig` — Ed25519 minisign signature created by the isolated `release` environment key.
3. CycloneDX SBOM — machine-readable software bill of materials.
4. Sigstore / GitHub Build Provenance Attestations — cryptographically tying the archive back to the exact workflow and commit.

## Trusted Release Public Key

| Field | Value |
| :--- | :--- |
| Key ID | `13081604649E754A` |
| Minisign Public Key | `RWRKdZ5kBBYIE4uzvPmLWJJbB97SPP7NxGiTYpUy3BJaouSl7H5vx/ix` |
| Canonical Source | [`17robots/kit/dyn/kit/release_keys.txt`](https://github.com/17robots/kit/blob/main/dyn/kit/release_keys.txt) |

## Verify Manually

Next to the downloaded archive, `SHA256SUMS.txt`, and `SHA256SUMS.txt.minisig`:

```sh
# 1. Verify the Ed25519 signature on SHA256SUMS.txt
minisign -Vm SHA256SUMS.txt -P RWRKdZ5kBBYIE4uzvPmLWJJbB97SPP7NxGiTYpUy3BJaouSl7H5vx/ix

# 2. Verify the archive checksum
sha256sum -c --ignore-missing SHA256SUMS.txt

# 3. Verify GitHub Actions build provenance attestation
gh attestation verify TOOL-VERSION-linux-x86_64.tar.gz -R 17robots/TOOL \
  --signer-workflow 17robots/kit/.github/workflows/release.yml
```

## Verify with OpenSSL 3

If `minisign` is not installed, `kit` also ships an OpenSSL 3 verification script:

```sh
bash dyn/kit/scripts/release_sign.sh verify \
  RWRKdZ5kBBYIE4uzvPmLWJJbB97SPP7NxGiTYpUy3BJaouSl7H5vx/ix \
  SHA256SUMS.txt SHA256SUMS.txt.minisig
```

## Automatic Verification

- **`<tool> self-update`** verifies the Ed25519 signature against the keys compiled into the binary before checking `SHA256SUMS.txt`, refusing unsigned or unknown-key releases.
- **`mise use`** checks GitHub build provenance attestations automatically when installing releases from `github:17robots/*`.
