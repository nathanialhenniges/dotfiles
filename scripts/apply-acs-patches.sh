#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACS_DIR="${1:-$HOME/Developer/other/agent-config-sync}"
PATCH="$DOTFILES_DIR/patches/agent-config-sync/0001-skip-non-skills-and-honor-filters.patch"
EXPECTED_ORIGIN="https://github.com/B0llerwagen/agent-config-sync.git"

die() {
  echo "error: $*" >&2
  exit 1
}

[[ -d "$ACS_DIR/.git" || -f "$ACS_DIR/.git" ]] || die "not an acs Git checkout: $ACS_DIR"
[[ "$(git -C "$ACS_DIR" remote get-url origin)" == "$EXPECTED_ORIGIN" ]] || die "unexpected acs origin in $ACS_DIR"

if git -C "$ACS_DIR" apply --reverse --check "$PATCH" >/dev/null 2>&1; then
  echo "acs fixes are already present in $ACS_DIR"
  exit 0
fi

if ! git -C "$ACS_DIR" apply --check "$PATCH" >/dev/null 2>&1; then
  die "patch does not apply cleanly; inspect $ACS_DIR before changing it"
fi

git -C "$ACS_DIR" apply "$PATCH"
echo "Applied dotfiles acs patch to $ACS_DIR"
