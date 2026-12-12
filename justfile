set shell := ["bash", "-euo", "pipefail", "-c"]

# Fetch vendored Dyn dependencies (kit/site)
deps:
  dyn get

# Type-check and lint the pure-Dyn site generator
check:
  dyn check site
  dyn vet site
  dyn fmt --check site

# Format Dyn sources
fmt:
  dyn fmt site

# Build the static site into build/site using the pure-Dyn generator
site:
  mkdir -p build
  dyn build site --release --output build/hub-site
  build/hub-site . build/site

# Compile, generate, and validate HTML, links, anchors, search index & JS
site-check: check
  python3 tests/site.py

# Build and serve locally on http://127.0.0.1:8080
serve port="8080": site
  python3 -m http.server {{port}} --bind 127.0.0.1 --directory build/site
