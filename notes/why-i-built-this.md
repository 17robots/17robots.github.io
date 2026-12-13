If you click around the [Tools](/tools/) page, you'll see a bunch of four-letter words starting with `d` — `dyn`, `dcf`, `draw`, `dam`, `desk`, `dial`, `door`, `deck`, `dna`.

That looks intimidating if you assume you're supposed to learn all of them at once. You aren't.

## How this actually happened

I didn't sit down to build an "enterprise cloud platform." I was building a small systems language ([Dyn](https://17robots.github.io/dyn/)) and a typed config format ([DCF](https://17robots.github.io/dcf/)) because I wanted native binaries with zero runtime bloat and config files that catch typos before deploy time.

The fastest way to find every real bug in a language and config format is to build real software you actually use yourself. For me, that was my own homelab and side projects.

- I wanted a `justfile` runner whose recipes could also run behind a human approval button on a server, so I built **[Deck](https://17robots.github.io/deck/)** (task runner & gated pipelines).
- I wanted private access to my homelab services and databases without leaving SSH open or running a heavy bastion, so I built **[Door](https://17robots.github.io/door/)** (zero-trust access & browser app launcher).
- I wanted one tiny binary for app secrets, SOPS-style git encryption, Transit KMS, and personal 2FA codes, so I built **[Dial](https://17robots.github.io/dial/)**.
- And eventually I wanted typed replacements for Dockerfiles, Terraform, and Docker Compose/Nomad that all spoke the same `.dcf` config language — **[Draw](https://17robots.github.io/draw/)**, **[Dam](https://17robots.github.io/dam/)**, and **[Desk](https://17robots.github.io/desk/)**.

Because each one is a single native binary with its own scope, they work completely independently. You can run `deck` on a Go repo without touching anything else, or use `door` in front of an existing Postgres server.

## Honest status (read this before running in prod)

All of these are **0.x** open-source projects (MIT licensed) built and maintained by one person.

- **What is solid:** Every release is built in CI with Ed25519-signed `SHA256SUMS.txt`, CycloneDX SBOMs, and GitHub SLSA attestations. The tools have extensive unit, memory, race, and smoke tests, and I run them on my own setup. They're genuinely fun and fast for homelabs, personal servers, indie projects, and learning.
- **What they are not (yet):** They have **not** had an independent third-party cryptography or security audit, and `0.x` means config schemas or flags can still evolve before `1.0`. Don't rip out a regulated company's Kubernetes or Vault cluster on a Friday because of a weekend blog post.

## Where to start (in under a minute)

If you're curious, don't try to absorb the whole catalog. Pick **one** of these:

1. **Try one standalone binary** — **[Deck](https://17robots.github.io/deck/)** (replaces `just` + adds approval gates) or **[Door](https://17robots.github.io/door/)** (replaces SSH bastions + browser app launcher):
   ```sh
   brew tap 17robots/tap
   brew install deck
   deck init && deck list
   ```
2. **Or click around all 4 web consoles in 10 seconds** with zero setup via [starter-stack](https://github.com/17robots/starter-stack):
   ```sh
   git clone https://github.com/17robots/starter-stack.git
   cd starter-stack
   mise trust && mise install
   mise exec -- deck run demo
   ```
   That boots populated local instances of Dial, Door, Desk, and Deck wired together with the sidebar suite switcher, and cleans everything up on `Ctrl-C`.

If you try one of them and hit a rough edge, open an issue — I read every single one.
