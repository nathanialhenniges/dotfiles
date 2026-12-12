#!/bin/bash
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch/home"
CONFIG_DIR="$scratch/checkout with spaces/config"
OS=Linux
mkdir -p "$CONFIG_DIR/folder with spaces" "$HOME/folder with spaces"
file="$CONFIG_DIR/folder with spaces/settings"
target="$HOME/folder with spaces/settings"
printf 'managed\n' > "$file"
printf 'original\n' > "$target"

# Exercise the real copy loop without running the package bootstrap.
source "$repo/lib/bootstrap.sh"
die() { exit 1; }
copy_loop="$(sed -n '/^# Copy dotfiles (with backup/,/^# Make scripts executable/p' "$repo/install.sh")"
eval "$copy_loop"
[[ "$(cat "$target")" == managed && "$(cat "$target.backup")" == original ]]

if (copy_preserving_local() { printf 'partial\n' > "$3"; return 1; }
    eval "$copy_loop"); then
  echo 'Failed staging was reported as success' >&2
  exit 1
fi
[[ "$(cat "$target")" == managed && "$(cat "$target.backup")" == original ]]
echo 'PASS: spaced paths and failed staging preserve installed files'
