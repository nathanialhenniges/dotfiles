#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dry_run=false
profile=""

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=true; shift ;;
    --profile)
      [[ $# -ge 2 && -n "$2" ]] || die "--profile requires a name"
      profile="$2"
      shift 2
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./update.sh [--profile linux-desktop|server|mac-mini] [--dry-run]

Fast-forward this trusted dotfiles checkout, then apply the current
platform's selected profile. This never commits or pushes changes.

Standard macOS needs no flag. Use --profile mac-mini for the Mac mini.
Linux requires --profile linux-desktop or --profile server.
The server profile applies shell files only; it does not rerun provisioning.
EOF
      exit 0
      ;;
    *) die "unknown option: $1" ;;
  esac
done

[[ "$(git -C "$repo_dir" rev-parse --show-toplevel 2>/dev/null)" == "$repo_dir" ]] || \
  die "update.sh must live at the root of its Git checkout"

origin_url="$(git -C "$repo_dir" config --get remote.origin.url || true)"
case "$origin_url" in
  https://github.com/nathanialhenniges/dotfiles|https://github.com/nathanialhenniges/dotfiles.git|git@github.com:nathanialhenniges/dotfiles.git|ssh://git@github.com/nathanialhenniges/dotfiles.git) ;;
  *) die "origin is not nathanialhenniges/dotfiles: ${origin_url:-missing}" ;;
esac

branch="$(git -C "$repo_dir" branch --show-current)"
[[ "$branch" == "main" ]] || die "checkout must be on main, not ${branch:-detached HEAD}"
[[ -z "$(git -C "$repo_dir" status --porcelain)" ]] || die "worktree is not clean; review or stash local changes first"

# Linux has to say which profile it wants. Two very different kinds of Linux box
# read this repo: a desktop, and the server/devbox that server-dev.sh provisions
# from config/server. A bare run used to assume desktop and overwrite a devbox's
# shell config with 100+ lines of the wrong profile — mrdemonwolf-dev and
# kommit-dev were both one keystroke away from it.
#
# ponytail: the same explicit flag sync.sh already requires, not a new heuristic.
# Detecting "is this a desktop?" is a guess that is right until it is not, and
# the two scripts disagreeing about the answer is worse than either answer.
platform="$(uname -s)"
case "$platform" in
  Darwin)
    case "$profile" in
      '') apply_command=("$repo_dir/install.sh" --apply-only) ;;
      mac-mini) apply_command=("$repo_dir/mini.sh") ;;
      *) die "unknown profile: $profile" ;;
    esac
    ;;
  Linux)
    case "$profile" in
      server) apply_command=("$repo_dir/server-apply.sh") ;;
      linux-desktop) apply_command=("$repo_dir/linux-desktop.sh") ;;
      '')
        printf 'error: on Linux, name the profile: ./update.sh --profile linux-desktop or --profile server\n' >&2
        exit 1
        ;;
      *) die "unknown profile: $profile" ;;
    esac
    ;;
  *) die "unsupported platform: $platform" ;;
esac

apply_profile() {
  "${apply_command[@]}" "$@"
  if [[ "$profile" == mac-mini ]]; then
    "$repo_dir/install.sh" --orca-tools-only "$@"
    if [[ -d "$HOME/.codex" || -d "$HOME/.claude" ]]; then
      python3 "$repo_dir/scripts/apply-agent-instructions.py" --creators-only "$@"
    fi
  fi
}

if [[ "$dry_run" == "true" ]]; then
  printf 'Would fetch origin/main and merge it with --ff-only.\n'
  apply_profile --dry-run
  if [[ "$platform" == Darwin && -z "$profile" ]]; then
    printf 'Would upgrade claude-swap if installed via pipx.\n'
  fi
  exit 0
fi

git -C "$repo_dir" fetch origin main
git -C "$repo_dir" merge --ff-only origin/main
apply_profile

if [[ "$platform" == Darwin && -z "$profile" ]]; then
  if command -v pipx >/dev/null && pipx runpip claude-swap show claude-swap >/dev/null 2>&1; then
    pipx upgrade claude-swap
  else
    printf 'claude-swap is not installed via pipx; see README.md for setup.\n'
  fi
fi

printf 'Dotfiles updated and applied. No commit or push was made.\n'
