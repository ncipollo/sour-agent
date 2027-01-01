# sour-agent

Base [sour](https://github.com/ncipollo/sour) configuration for running agents in a macOS VM.

- **Image** (`image.toml`, `scripts/setup.sh`): macOS 27 with:
  - `gh` and Claude Code, with the `workflow` plugin from
    [slop-shop](https://github.com/ncipollo/slop-shop), set to auto-update
  - [pi](https://www.npmjs.com/package/@earendil-works/pi-coding-agent), installed with `pnpm`
  - the latest stable Rust
  - `summoning-circle` (run as `summon`), `sheepit` and `smell`, built from their default branches
- **Policy** (`policy.toml`): every host name on ports 80 and 443, with Amazon denied as a test.

**Requires a `sour` release with `host = "*"`**
([sour#81](https://github.com/ncipollo/sour/pull/81)). Older versions reject the policy. With open
access, anything the VM can read can be sent to any host that is not denied.

## Use it

In this repository:

```sh
sour setup
sour image build
sour doctor --image sour-golden-agent
sour run --image sour-golden-agent
```

In your own project, create `sour.toml`:

```toml
version = 1
extends = "ncipollo/sour-agent"
extends_secrets = true
```

and run the same commands.

## GitHub sign-in

`gh` and `git` over HTTPS are signed in on every run. When a run starts, the proxy on your Mac reads
`gh auth token` and adds it to requests to `github.com` and `api.github.com`. The VM never holds the
token, only a placeholder in `GH_TOKEN`.

- Anything in the VM can **use** the token for whatever it permits, private and write access
  included. Sign the host in with a narrower token to limit that.
- `extends_secrets = true` lets this repository's policy run commands on your Mac. A VM that can push
  here could change them for your later runs. Pin a commit you have read with
  `extends = "ncipollo/sour-agent#<commit>"`.

## Other sign-ins

Each run's VM is deleted when it shuts down. To keep a `claude` or `pi` sign-in, save the run to a
second image, then shut the VM down from inside:

```sh
sour run --image sour-golden-agent --save-as sour-agent-signed-in
```

Run that image from then on. Everything in the VM is saved, and anything running there can read the
credentials. To keep API keys on the host instead, add `[[inject]]` rules to your own policy
(`sour info secrets`). Git over SSH does not work, so use HTTPS.

## Check the deny test

```sh
sour policy check policy.toml --host www.amazon.com   # deny
sour policy check policy.toml --host github.com       # allow
```
