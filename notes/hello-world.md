This is a small corner of the web for notes, devlogs, and whatever I happen to be tinkering on.

The whole site — this page, the [Tools](/tools/) directory, the Atom [feed](/feed.xml), and the documentation guides — is compiled by a single static generator written in [Dyn](https://17robots.github.io/dyn/).

```sh
dyn build site --release --output build/hub-site
build/hub-site . build/site
```

Adding a note is just a Markdown file in `notes/` and one line in `notes/index.txt`. More soon.
