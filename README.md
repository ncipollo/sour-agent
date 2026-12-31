# sour-agent

Base [sour](https://github.com/ncipollo/sour) configuration for running agents in a macOS VM.

- **Image** (`image.toml`): macOS 27 with Homebrew, `gh` and Claude Code.
- **Policy** (`policy.toml`): a broad list of developer hosts, with Amazon denied as a test.
  `sour` has no "allow all", so anything not listed is refused.

## Use it

In your own project, create `image.toml`:

```toml
version = 1
extends = "ncipollo/sour-agent"
```

and `policy.toml`:

```toml
version = 1
extends = "ncipollo/sour-agent"
```

Then:

```sh
sour setup
sour image build --file image.toml
sour run --image sour-golden-agent --policy policy.toml
```

No credentials are included. Sign in to `gh` and `claude` inside the VM, or add `[[inject]]` rules
to your own policy (`sour info secrets`).

## Check the deny test

```sh
sour policy check policy.toml --host www.amazon.com   # deny
sour policy check policy.toml --host github.com       # allow
```
