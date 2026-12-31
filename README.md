# sour-agent

Base [sour](https://github.com/ncipollo/sour) configuration for running agents in a macOS VM.

- **Image** (`image.toml`): macOS 27 with Homebrew, `gh` and Claude Code.
- **Policy** (`policy.toml`): every host name on ports 80 and 443, with Amazon denied as a test.

**Requires a `sour` release with `host = "*"`**
([sour#81](https://github.com/ncipollo/sour/pull/81)). Older versions reject the policy. With open
access, anything the VM can read can be sent to any host that is not denied.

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
sour doctor --image sour-golden-agent
sour run --image sour-golden-agent --policy policy.toml
```

## Signing in

No credentials are included, and each run's VM is deleted when it shuts down. To keep a `gh` or
`claude` sign-in, save the run to a second image, then shut the VM down from inside:

```sh
sour run --image sour-golden-agent --policy policy.toml --save-as sour-agent-signed-in
```

Run that image from then on. Everything in the VM is saved, and anything running there can read the
credentials. To keep keys on the host instead, add `[[inject]]` rules to your own policy
(`sour info secrets`). Git over SSH does not work, so use HTTPS.

## Check the deny test

```sh
sour policy check policy.toml --host www.amazon.com   # deny
sour policy check policy.toml --host github.com       # allow
```
