# 17robots.github.io

Landing hub and ecosystem guide for [17robots](https://github.com/17robots) — built by a pure-[Dyn](https://17robots.github.io/dyn/) static site generator powered by [kit/site](https://github.com/17robots/kit).

## Featured Projects

- **Language & Config:** [Dyn](https://17robots.github.io/dyn/), [DCF](https://17robots.github.io/dcf/)
- **Infrastructure & Delivery:** [Draw](https://17robots.github.io/draw/), [Dam](https://17robots.github.io/dam/), [Desk](https://17robots.github.io/desk/), [Dial](https://17robots.github.io/dial/), [Door](https://17robots.github.io/door/), [Deck](https://17robots.github.io/deck/)
- **Apps & Editors:** [Trackr](https://github.com/17robots/trackr), [DNA](https://github.com/17robots/dna)
- **Shared Core & Tooling:** [Kit](https://github.com/17robots/kit), [Dyn Editors & Grammars](https://github.com/17robots/dyn-editors)

## Build & Validate

```sh
just site        # compile pure-Dyn generator & build into build/site/
just site-check  # dyn check, dyn vet, dyn fmt --check & tests/site.py
just serve       # build and preview at http://127.0.0.1:8080
```
