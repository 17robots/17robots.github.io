# Infrastructure Stack

Every infrastructure tool in the 17robots suite is designed to work standalone alongside your existing tools — Podman, Docker, AWS, GCP, DigitalOcean, Cloudflare, Terraform, or Kubernetes. When you compose them together, each layer has one clear owner and communicates through typed **DCF** files instead of brittle shell glue.

## End-to-End Delivery Flow

```sh
git push / PR merge
   │
   ▼
  deck   ──▶  1. tests & runs `draw build` (signed OCI image + SBOM + .dcf manifest)
         ──▶  2. runs `dam project apply` (cloud VPCs, nodes, dial, door + handoff .dcf)
         ──▶  3. runs `desk federation rollout --set-image ...` (progressive waves + rollback)

Operators connect privately through `door` (JIT approval + recording) — zero public SSH.
Workloads fetch runtime credentials from `dial://...` — zero plaintext secrets in git or state.
```

## Layer by Layer

### 1. Bake Artifacts with Draw

[Draw](https://17robots.github.io/draw/) replaces both Dockerfiles and Packer templates with schema-checked `.dcf` recipes (`//@schema $draw/recipe`). It builds multi-stage OCI container images and golden VM images (AWS AMI, GCP, DigitalOcean, QEMU), enforces SBOM package deny gates, signs digests with Ed25519, and writes an immutable `.dcf` artifact manifest containing `IMAGE`, `ARTIFACT_ID`, and hashes.

```dcf
//@schema $draw/recipe
name = api
target = oci

stages {
  build {
    from = "alpine:3.21"
    copy = [{ src = "./build/api", dst = "/usr/local/bin/api" }]
    entrypoint = ["/usr/local/bin/api"]
  }
}
```

### 2. Provision & Wire Infrastructure with Dam

[Dam](https://17robots.github.io/dam/) is the declarative infrastructure and wiring layer underneath the rest of the suite. Rather than replacing `draw`, `dial`, `desk`, or `door`, `dam` provisions *where* they run (local dev, SSH systemd hosts, or cloud VPCs/VMs on AWS, GCP, DigitalOcean, and Cloudflare) and connects them in dependency order via `${ref.*}` references — for example building an image with `draw.image`, generating secrets & least-privilege tokens in `dial.*`, bootstrapping `desk.control_plane` / `desk.agent` and `door.server` / `door.target`, and applying your `desk` manifest via `desk.apply`. It enforces lifecycle guardrails (`prevent_destroy`, `create_before_destroy`, `ignore_changes`), Policy-as-Code rules, cost gates, AEAD-encrypted secrets, drift detection, and SQLite or PostgreSQL/S3 remote state.

```dcf
//@schema $dam/stack
name = prod-infra

resources {
  postgres {
    kind = aws.rds_instance
    lifecycle { prevent_destroy = true }
    sensitive = [master_password]
    props { identifier = "app-pg", master_password = "${secret.db_pw}" }
  }
}
```

### 3. Run Workloads with Desk

[Desk](https://17robots.github.io/desk/) orchestrates OCI containers and native processes from laptop (`desk dev`) to multi-node production fleets. It replaces YAML templates and Helm charts with DCF `extend` inheritance, includes built-in Postgres and Redis operators, WireGuard mesh networking, pure-Dyn Let's Encrypt ACME TLS, rolling health-checked updates, GitOps sync, and a built-in terminal UI (`desk ui`).

```dcf
//@schema $desk/cluster
name = prod
workloads = [
  {
    extend "./base/api.dcf"
    draw = "../draw/api.dcf"
    bind = ["postgres.main"]
    depends_on = ["postgres.main"]
    ingress { host = "api.example.com", path = "/", port = 8080 }
  }
]
```

### 4. Seal Secrets & Mint Certificates with Dial

[Dial](https://17robots.github.io/dial/) provides Shamir-sealed secret storage, a HashiCorp Vault Transit-compatible KMS (`/v1/transit/...` used directly by Dam and Desk), versioned KV v2 secrets, Doppler-style process injection (`dial run`), SOPS-style in-place `.dcf` encryption (`dial encrypt`), an internal Ed25519 X.509 v3 PKI CA, and a personal password + TOTP vault.

### 5. Zero-Inbound Private Access with Door

[Door](https://17robots.github.io/door/) eliminates public bastion hosts and exposed SSH ports. Outbound connectors inside your private VPC dial out to a Door gateway; operators authenticate with short-lived Dial access certificates and request JIT peer-approved tunnels to SSH, PostgreSQL, Redis, HTTP, or raw TCP backends with full session recording.

### 6. Gate Changes with Deck

[Deck](https://17robots.github.io/deck/) uses one `deck.dcf` file both locally (like `just`) and on a server as a change-managed pipeline service. Steps before an `approve` gate run first, their artifacts are SHA-256 bound, and protected approval gates cannot be removed or bypassed by a pull request commit. Every action is recorded in a keyed HMAC audit chain.

## Try the Progressive Example (`starter-stack`)

Want to see all 6 tools working together — starting simple and layering one tool at a time? Clone **[17robots/starter-stack](https://github.com/17robots/starter-stack)**:

1. **Stage 1 (`stages/01-deck/`)** — 1 file (`deck.dcf`) to run and test a zero-dep HTTP service.
2. **Stage 2 (`stages/02-draw/`)** — add a non-root OCI image recipe (`app.image.dcf`).
3. **Stage 3 (`stages/03-desk/`)** — run and health-check the container with `desk`.
4. **Stage 4 (`stages/04-dial/`)** — move runtime secrets to `dial://app/signing_secret` + admission policies.
5. **Stage 5 (`stages/05-door/`)** — put the app and control plane behind audited zero-trust browser & CLI access.
6. **Stage 6 (`stages/06-dam/` + repo root)** — standalone `dam` stack, then the complete 10-resource declarative stack with policy guardrails, offline mocked tests, and an approval-gated `deck` deploy pipeline.
7. **Stage 7 (`stages/07-cloud-production/`)** — full AWS + Cloudflare + SSH production stack showing everything `dam` provisions *outside* `desk` (VPC, managed RDS Postgres, S3, ECR, IAM, DNS, EC2 VMs, host sysctl), installing `dial`/`desk`/`door` over SSH, generating the RDS password inside `dial`, and handing workloads off to `desk.apply`.

```sh
git clone https://github.com/17robots/starter-stack.git
cd starter-stack
mise trust && mise install
mise exec -- deck run validate && mise exec -- deck run test
```
