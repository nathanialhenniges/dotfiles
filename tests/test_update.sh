#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
test_root="$(mktemp -d)"
trap 'rm -rf "$test_root"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

fixture="$test_root/dotfiles"
remote="$test_root/remote.git"
publisher="$test_root/publisher"
fake_bin="$test_root/bin"
home_dir="$test_root/home"
mkdir -p "$fixture/config/.config/ghostty" "$fixture/config/.config/ohmyposh" \
  "$fixture/config/.scripts" "$fixture/profiles/linux-desktop/.config/ghostty" \
  "$fixture/profiles/mac-mini" \
  "$fixture/tests" "$fixture/lib" "$fake_bin" "$home_dir"

cp "$repo_dir/install.sh" "$repo_dir/update.sh" "$repo_dir/linux-desktop.sh" "$repo_dir/mini.sh" "$fixture/"
cp "$repo_dir/server-apply.sh" "$fixture/"
mkdir -p "$fixture/scripts" "$fixture/config/agent/codex" "$fixture/config/agent/shared" "$fixture/docs/creator-projects/guides"
cp "$repo_dir/scripts/apply-agent-instructions.py" "$repo_dir/scripts/retired-creator-skills.tsv" "$fixture/scripts/"
cp "$repo_dir/config/agent/codex/AGENTS.md" "$fixture/config/agent/codex/"
cp "$repo_dir/config/agent/shared/communication.md" "$fixture/config/agent/shared/"
cp "$repo_dir/docs/creator-projects/README.md" "$fixture/docs/creator-projects/"
cp "$repo_dir"/docs/creator-projects/guides/*.md "$fixture/docs/creator-projects/guides/"
mkdir -p "$home_dir/.codex/skills/handoff"
printf 'old test copy\n' > "$home_dir/.codex/skills/handoff/SKILL.md"
python3 - "$fixture" "$home_dir" <<'PY'
import pathlib, runpy, sys
root, home = map(pathlib.Path, sys.argv[1:])
old = runpy.run_path(str(root / 'scripts/apply-agent-instructions.py'))
digest = old['fingerprint'](home / '.codex/skills/handoff')
(root / 'scripts/retired-creator-skills.tsv').write_text(f'handoff\tmrdw-handoff.md\t{digest}\n')
PY
cp -R "$repo_dir/config/server" "$fixture/config/"
cp "$repo_dir/lib/bootstrap.sh" "$fixture/lib/"
for file in .zshrc .zprofile .p10k.zsh .profile .aliases .nuxtrc; do
  cp "$repo_dir/config/$file" "$fixture/config/$file"
done
cp "$repo_dir/config/.config/ghostty/config" "$fixture/config/.config/ghostty/config"
cp "$repo_dir/config/.config/ohmyposh/mrdemonwolf.omp.json" "$fixture/config/.config/ohmyposh/"
cp "$repo_dir/config/.scripts/yt-archive-project" "$fixture/config/.scripts/"
cp "$repo_dir/config/.scripts/obs-scenes-backup" "$fixture/config/.scripts/"
mkdir -p "$fixture/config/.local/share"
cp -R "$repo_dir/config/.local/share/orca-tools" "$fixture/config/.local/share/"
cp "$repo_dir/profiles/linux-desktop/.zshrc" "$repo_dir/profiles/linux-desktop/.aliases" \
  "$fixture/profiles/linux-desktop/"
cp "$repo_dir/profiles/linux-desktop/.config/ghostty/config" \
  "$fixture/profiles/linux-desktop/.config/ghostty/config"
cp "$repo_dir/profiles/mac-mini/.zshrc" "$fixture/profiles/mac-mini/.zshrc"

cat > "$fake_bin/uname" <<'EOF'
#!/bin/sh
printf '%s\n' "${FAKE_UNAME:-Darwin}"
EOF
cat > "$fake_bin/id" <<'EOF'
#!/bin/sh
if [ "${1:-}" = "-u" ]; then printf '501\n'; else exec /usr/bin/id "$@"; fi
EOF
cat > "$fake_bin/pipx" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$HOME/pipx-calls"
case "$*" in
  'runpip claude-swap show claude-swap'|'upgrade claude-swap') exit 0 ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$fake_bin/pipx"
chmod +x "$fixture/install.sh" "$fixture/update.sh" "$fixture/linux-desktop.sh" \
  "$fixture/mini.sh" "$fake_bin/uname" "$fake_bin/id"

git -C "$fixture" init -q -b main
git -C "$fixture" add .
git -C "$fixture" -c user.name=Test -c user.email=test@example.com \
  -c commit.gpgsign=false commit -qm initial
git clone -q --bare "$fixture" "$remote"
git -C "$fixture" remote add origin https://github.com/nathanialhenniges/dotfiles.git
git -C "$fixture" config "url.file://$remote.insteadOf" https://github.com/nathanialhenniges/dotfiles.git

git clone -q "$remote" "$publisher"
printf 'remote update\n' > "$publisher/REMOTE_MARKER"
git -C "$publisher" add REMOTE_MARKER
git -C "$publisher" -c user.name=Test -c user.email=test@example.com \
  -c commit.gpgsign=false commit -qm remote
git -C "$publisher" push -q origin main

printf 'original user zsh\n' > "$home_dir/.zshrc"
env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/update.sh" --dry-run >/dev/null
[[ -f "$home_dir/.codex/skills/handoff/SKILL.md" && ! -e "$home_dir/.codex/AGENTS.md" ]] || fail "agent dry run changed files"
output="$(env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/update.sh")"
[[ ! -e "$home_dir/.codex/skills/handoff" && ! -e "$home_dir/.claude" ]] || fail "agent migration scope"
grep -q 'docs/creator-projects/README.md' "$home_dir/.codex/AGENTS.md" || fail "missing creator guidance"
grep -q 'Codex model selection' "$home_dir/.codex/AGENTS.md" || fail "missing Codex preferences"
grep -qx 'old test copy' "$home_dir"/.local/state/dotfiles/creator-skills-*/.codex/skills/handoff/SKILL.md || fail "missing skill backup"
[[ -f "$fixture/REMOTE_MARKER" ]] || fail "origin/main was not fast-forwarded"
cmp -s "$fixture/config/.zshrc" "$home_dir/.zshrc" || fail "macOS zshrc was not applied"
grep -qxF 'original user zsh' "$home_dir/.zshrc.backup" || fail "original macOS file was not backed up"
cmp -s "$fixture/config/.config/ghostty/config" \
  "$home_dir/Library/Application Support/com.mitchellh.ghostty/config" || fail "macOS Ghostty mapping failed"
[[ "$output" == *"No commit or push was made"* ]] || fail "update completion was unclear"
[[ ! -e "$home_dir/server" && ! -e "$home_dir/agent" && ! -e "$home_dir/sharedhosting" ]] || \
  fail "excluded profile was applied"

grep -qx 'upgrade claude-swap' "$home_dir/pipx-calls" || fail "macOS update did not upgrade claude-swap"
mini_home="$test_root/mini-home"
mkdir -p "$mini_home"
mini_dry_run="$(env PATH="$fake_bin:$PATH" HOME="$mini_home" "$fixture/update.sh" --profile mac-mini --dry-run)"
[[ "$mini_dry_run" == *"Would apply $mini_home/.zshrc"* ]] || fail "Mac mini dry run did not use its profile"
[[ -z "$(find "$mini_home" -mindepth 1 -print -quit)" ]] || fail "Mac mini dry run wrote to HOME"
mkdir "$mini_home/.claude"
mini_output="$(env PATH="$fake_bin:$PATH" HOME="$mini_home" "$fixture/update.sh" --profile mac-mini)"
grep -q 'docs/creator-projects/README.md' "$mini_home/.claude/rules/communication.md" || fail "Mac mini missing creator guidance"
grep -q 'Project instructions and skills' "$mini_home/.claude/rules/communication.md" || fail "missing shared workflow"
if grep -q 'Codex model selection' "$mini_home/.claude/rules/communication.md"; then fail "Codex preferences leaked"; fi
[[ ! -e "$mini_home/.codex" ]] || fail "Mac mini added unused agent"
for tool in orca-repo-icon.cjs repo-icon-prompt.md; do
  for applied_home in "$home_dir" "$mini_home"; do
    cmp -s "$fixture/config/.local/share/orca-tools/$tool" "$applied_home/.local/share/orca-tools/$tool" || fail "Orca helper not applied: $tool"
  done
done
[[ ! -e "$mini_home/pipx-calls" ]] || fail "Mac mini invoked pipx"
grep -q 'robbyrussell' "$mini_home/.zshrc" || fail "Mac mini profile was not applied"
grep -q 'No commit or push was made' <<< "$mini_output" || fail "Mac mini update completion was unclear"
grep -Fq 'plugins=(git fzf-tab zsh-autosuggestions zsh-syntax-highlighting)' "$mini_home/.zshrc" || \
  fail "Mac mini Oh My Zsh setup is incomplete"
grep -Fq 'if command -v fnm' "$mini_home/.zshrc" || fail "Mac mini fnm guard is missing"
grep -Eq 'brew install|npm install|curl .*install' "$fixture/mini.sh" && \
  fail "Mac mini updater installs developer tools"

printf 'local second edit\n' > "$home_dir/.zshrc"
env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/install.sh" --apply-only >/dev/null
grep -qxF 'original user zsh' "$home_dir/.zshrc.backup" || fail "existing backup was overwritten"

dry_home="$test_root/dry-home"
mkdir -p "$dry_home"
dry_output="$(env PATH="$fake_bin:$PATH" HOME="$dry_home" "$fixture/update.sh" --dry-run)"
[[ "$dry_output" == *"Would fetch origin/main"* && "$dry_output" == *"No files changed"* ]] || \
  fail "macOS dry run was not complete"
[[ -z "$(find "$dry_home" -mindepth 1 -print -quit)" ]] || fail "dry run wrote to HOME"

unsafe_home="$test_root/unsafe-home"
outside="$test_root/outside"
mkdir -p "$unsafe_home" "$outside"
ln -s "$outside" "$unsafe_home/.config"
if unsafe_output="$(env PATH="$fake_bin:$PATH" HOME="$unsafe_home" "$fixture/install.sh" --apply-only 2>&1)"; then
  fail "symbolic-link destination was accepted: $unsafe_output"
fi
[[ ! -e "$unsafe_home/.zshrc" ]] || fail "failed preflight partially applied files"

linux_home="$test_root/linux-home"
mkdir -p "$linux_home"

# A bare Linux run must refuse. mrdemonwolf-dev and kommit-dev are Linux but run
# the server profile, so assuming "desktop" would overwrite their shell config
# with 100+ lines of the wrong file.
if bare_linux="$(env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$linux_home" \
    "$fixture/update.sh" --dry-run 2>&1)"; then
  fail "bare Linux run was accepted without --profile: $bare_linux"
fi
[[ "$bare_linux" == *"name the profile"* ]] || fail "Linux refusal did not explain itself: $bare_linux"
[[ -z "$(find "$linux_home" -mindepth 1 -print -quit)" ]] || fail "refused Linux run wrote to HOME"

if bad_profile="$(env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$linux_home" \
    "$fixture/update.sh" --profile invalid --dry-run 2>&1)"; then
  fail "unknown Linux profile was accepted: $bad_profile"
fi

# macOS must keep working with no flag at all.
mac_noflag_home="$test_root/mac-noflag"
mkdir -p "$mac_noflag_home"
mac_noflag="$(env PATH="$fake_bin:$PATH" HOME="$mac_noflag_home" "$fixture/update.sh" --dry-run 2>&1)" || \
  fail "macOS dry run started requiring a profile"
[[ "$mac_noflag" == *"No files changed"* ]] || fail "macOS dry run regressed: $mac_noflag"

linux_output="$(env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$linux_home" \
  "$fixture/update.sh" --profile linux-desktop --dry-run)"
[[ "$linux_output" == *"would apply .zshrc"* && "$linux_output" == *"No files changed"* && \
   "$linux_output" != *"Library/Application Support"* ]] || \
  fail "Linux updater did not dispatch only the desktop profile: $linux_output"
[[ -z "$(find "$linux_home" -mindepth 1 -print -quit)" ]] || fail "Linux dry run wrote to HOME"

server_home="$test_root/server-home"
mkdir -p "$server_home"
server_dry="$(env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$server_home" "$fixture/update.sh" --profile server --dry-run)"
[[ "$server_dry" == *"would apply .zshrc"* ]] || fail "server profile not dispatched"
[[ -z "$(find "$server_home" -mindepth 1 -print -quit)" ]] || fail "server dry run wrote files"
env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$server_home" "$fixture/update.sh" --profile server >/dev/null
[[ ! -e "$server_home/pipx-calls" ]] || fail "server invoked pipx"
cmp "$fixture/config/server/.zshrc" "$server_home/.zshrc" || fail "server shell not applied"
printf 'host-only setting\n' > "$server_home/.zshrc.local"
printf '\n# new server alias\n' >> "$fixture/config/server/.aliases"
git -C "$fixture" add config/server/.aliases
git -C "$fixture" -c user.name=Test -c user.email=test@example.com -c commit.gpgsign=false commit -qm server-update
env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$server_home" "$fixture/server-apply.sh" >/dev/null
cmp "$fixture/config/server/.aliases" "$server_home/.aliases" || fail "known historical config not updated"
[[ -n "$(find "$server_home" -name '.server-dotfiles-backup.*' -print -quit)" ]] || fail "backup missing"
grep -qxF 'host-only setting' "$server_home/.zshrc.local" || fail "local overrides changed"
printf 'private local edit\n' >> "$server_home/.aliases"
if env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$server_home" "$fixture/server-apply.sh" >/dev/null 2>&1; then
  fail "local edits overwritten"
fi
cp "$fixture/config/server/.aliases" "$server_home/.aliases"
rm "$server_home/.zshrc"
ln -s "$test_root/outside-zsh" "$server_home/.zshrc"
if env FAKE_UNAME=Linux PATH="$fake_bin:$PATH" HOME="$server_home" "$fixture/server-apply.sh" >/dev/null 2>&1; then
  fail "server symlink accepted"
fi

printf 'dirty\n' > "$fixture/dirty"
if env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/update.sh" --dry-run >/dev/null 2>&1; then
  fail "dirty worktree was accepted"
fi
rm "$fixture/dirty"

git -C "$fixture" config remote.origin.url https://github.com/someone-else/dotfiles.git
if env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/update.sh" --dry-run >/dev/null 2>&1; then
  fail "wrong origin was accepted"
fi

git -C "$fixture" config remote.origin.url https://github.com/nathanialhenniges/dotfiles.git
git -C "$fixture" switch -qc not-main
if env PATH="$fake_bin:$PATH" HOME="$home_dir" "$fixture/update.sh" --dry-run >/dev/null 2>&1; then
  fail "non-main branch was accepted"
fi

printf 'PASS: cross-platform updater safety checks\n'
