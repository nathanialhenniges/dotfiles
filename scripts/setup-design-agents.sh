#!/usr/bin/env bash
# Apply just the design workflow. Run with Codex, Claude Code, and npm on PATH.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_skills="$root/config/agent/codex/skills"
codex_dir="${CODEX_HOME:-$HOME/.codex}/skills"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
url=https://screenrove.com/mcp

for cmd in codex claude npx rsync; do command -v "$cmd" >/dev/null; done
backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"
mkdir -p "$backup_root"
backup_dir="$(mktemp -d "$backup_root/design-skills.XXXXXX")"
for client in codex claude; do
  if [[ "$client" == codex ]]; then dest="$codex_dir"; else dest="$claude_dir"; fi
  mkdir -p "$dest"
  for name in mrdw-design-references web-design-guidelines; do
    if [[ -L "$dest/$name" ]]; then
      echo "Refusing to update symlink: $dest/$name" >&2
      exit 1
    fi
    rsync -ac --backup --backup-dir="$backup_dir/$client/$name" "$source_skills/$name/" "$dest/$name/"
  done
done

if [[ "$codex_dir" == "$HOME/.codex/skills" && "$claude_dir" == "$HOME/.claude/skills" ]]; then
  python3 "$root/scripts/apply-agent-instructions.py" --creators-only
else
  echo "Use the Markdown design guides at $root/docs/creator-projects/README.md with custom agent homes."
fi

# Use the upstream installer for each client's compiled skill and native engine.
for provider in codex claude; do
  if [[ "$provider" == codex ]]; then
    skill="$HOME/.agents/skills/impeccable/SKILL.md"
  else
    skill="$claude_dir/impeccable/SKILL.md"
  fi
  if [[ ! -f "$skill" ]]; then
    npx --yes impeccable@4.13.8 install --providers="$provider" --global --no-hooks --yes
  fi
done

codex mcp get screenrove >/dev/null 2>&1 || codex mcp add screenrove --url "$url"
claude mcp get screenrove >/dev/null 2>&1 || claude mcp add --transport http --scope user screenrove "$url"
