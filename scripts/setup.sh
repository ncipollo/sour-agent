#!/bin/bash
# Runs once, while the image is built. Sign-ins do not exist yet, so only public sources work.
set -euo pipefail

# Every zsh reads this, including `sour exec -- zsh -c ...`.
cat >> ~/.zshenv <<'ENV'
export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME/bin:$PNPM_HOME:$HOME/.cargo/bin:/opt/homebrew/opt/rustup/bin:/opt/homebrew/bin:$PATH"
ENV
source ~/.zshenv

# Claude Code: the slop-shop marketplace and its workflow plugin.
claude plugin marketplace add https://github.com/ncipollo/slop-shop.git
claude plugin install workflow@slop-shop
# There is no command for auto-update.
known=~/.claude/plugins/known_marketplaces.json
jq '."slop-shop".autoUpdate = true' "$known" > "$known.new"
mv "$known.new" "$known"

# pi
pnpm add -g @earendil-works/pi-coding-agent

# Rust
rustup default stable

# Tools, built from source: `gh` cannot clone without a sign-in, and they publish no binaries.
for repo in summoning-circle sheepit smell; do
  cargo install --locked --git "https://github.com/ncipollo/$repo.git"
done

# Fail the build if anything is missing.
pi --version
rustc --version
sheepit --version
smell --version
command -v summon
claude plugin list
