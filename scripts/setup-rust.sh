#!/bin/bash
# Install the stable Rust toolchain for the current user.
set -euo pipefail

if [[ "$(id -u)" -eq 0 ]]; then
  echo 'Run Rust setup as your normal user, never as root.' >&2
  exit 1
fi
if [[ "$(uname -s)" == Darwin ]] && ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo 'Complete the Command Line Tools installation, then rerun Rust setup.' >&2
  exit 1
fi

if [[ -f "$HOME/.cargo/env" ]]; then
  export PATH="$HOME/.cargo/bin:$PATH"
  source "$HOME/.cargo/env"
fi
if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
  source "$HOME/.cargo/env"
fi
rustup component add rust-src rust-analyzer

for tool in rustup rustc cargo rustfmt cargo-clippy rust-analyzer; do
  resolved="$(command -v "$tool")"
  case "$resolved" in
    "$HOME/.cargo/"*|"$HOME/.rustup/"*) ;;
    *) echo "Unexpected $tool location: $resolved" >&2; exit 1 ;;
  esac
done
rustup show
rustc --version
cargo --version
rustfmt --version
cargo clippy -V
rust-analyzer --version
