#!/bin/bash
# Exercises the --agent-setup plugin wiring in server-dev.sh.
#
# The bug: AGENT_PLUGINS named `expo-deployment@expo-plugins`, every install was
# wrapped in `&>/dev/null || substep "... (already installed or unavailable)"`,
# and the marketplace add was wrapped the same way. When the expo marketplace
# failed to register, the two installs under it failed too — and the log said
# the same reassuring thing it says for a plugin you already have. A whole
# provisioning run on chi-01 reported success while installing nothing.
#
# So two things are checked here: that the arrays cannot drift apart again
# unnoticed (preflight), and that a real failure no longer looks like a no-op
# (agent_try).
set -u

SCRIPT="${1:-$(cd "$(dirname "$0")/.." && pwd)/server-dev.sh}"
ROOT="$(dirname "$SCRIPT")"
SETTINGS="$ROOT/config/agent/claude/settings.json"

# Pull in only the arrays and the two functions — sourcing server-dev.sh whole
# would run the installer.
log()     { :; }
# Mirrors lib/bootstrap.sh — it prints, and the printing is half of what these
# tests are about, so the stub must print too.
substep() { LAST_SUBSTEP="$*"; echo "    $*"; }
eval "$(awk '/^AGENT_MARKETPLACES=\(/,/^\)/'          "$SCRIPT")"
eval "$(awk '/^AGENT_PLUGINS=\(/,/^\)/'               "$SCRIPT")"
eval "$(awk '/^AGENT_SETUP_FAILURES=\(\)/'            "$SCRIPT")"
eval "$(awk '/^agent_try\(\) \{/,/^\}/'               "$SCRIPT")"
eval "$(awk '/^agent_forget_failure\(\) \{/,/^\}/'    "$SCRIPT")"
eval "$(awk '/^agent_plugin_preflight\(\) \{/,/^\}/'  "$SCRIPT")"

pass=0; fail=0

check() { # name expected actual
  local name=$1 want=$2 got=$3
  if [[ "$got" == "$want" ]]; then
    printf '  PASS  %-52s (%s)\n' "$name" "$want"
    pass=$((pass+1))
  else
    printf '  FAIL  %-52s want=%q got=%q\n' "$name" "$want" "$got"
    fail=$((fail+1))
  fi
}

echo "== arrays parsed =="
check "marketplaces found" "yes" "$([[ ${#AGENT_MARKETPLACES[@]} -gt 0 ]] && echo yes || echo no)"
check "plugins found"      "yes" "$([[ ${#AGENT_PLUGINS[@]} -gt 0 ]] && echo yes || echo no)"

echo "== every entry carries its alias =="
# `owner/repo=alias` — a bare `owner/repo` would make preflight compare against
# the repo path and silently pass nothing.
malformed=""
for m in "${AGENT_MARKETPLACES[@]}"; do
  [[ "$m" == */*=* ]] || malformed+="$m "
done
check "all marketplaces are owner/repo=alias" "" "$malformed"

echo "== preflight on the real arrays =="
agent_plugin_preflight >/dev/null 2>&1
check "real arrays agree" "0" "$?"
check "Agent Den ships the creator plugin" "yes" \
  "$(printf '%s\n' "${AGENT_PLUGINS[@]}" | grep -qx 'mrdw-skills@mrdemonwolf' && echo yes)"

echo "== preflight catches the chi-01 bug =="
# The exact shape of the original defect: a plugin pointing at an alias that no
# marketplace registers.
(
  AGENT_PLUGINS=(expo-deployment@expo-plugins)
  AGENT_MARKETPLACES=(expo/skills=something-else)
  agent_plugin_preflight >/dev/null 2>&1
)
check "unregistered marketplace rejected" "1" "$?"

echo "== agent_try tells the three cases apart =="
AGENT_SETUP_FAILURES=()

agent_try "ok-step" true
check "success reported plainly"   "ok-step" "$LAST_SUBSTEP"
check "success not counted failed" "0"       "${#AGENT_SETUP_FAILURES[@]}"

agent_try "dup-step" bash -c 'echo "Plugin already installed"; exit 1'
check "already-present distinguished" "dup-step (already present)" "$LAST_SUBSTEP"
check "already-present not a failure" "0"  "${#AGENT_SETUP_FAILURES[@]}"

agent_try "broken-step" bash -c 'echo "fatal: repository not found"; exit 1' >/dev/null
check "real failure counted" "1"            "${#AGENT_SETUP_FAILURES[@]}"
check "real failure named"   "broken-step"  "${AGENT_SETUP_FAILURES[0]}"

# The whole point: the operator must be able to see WHY, not just that.
out=$(agent_try "loud-step" bash -c 'echo "fatal: repository not found"; exit 1')
check "failure prints the error" "yes" "$(grep -q 'repository not found' <<<"$out" && echo yes || echo no)"
check "failure is marked FAILED" "yes" "$(grep -q 'FAILED' <<<"$out" && echo yes || echo no)"

out=$(agent_try "git-step" bash -c '
  echo "fatal: repository https://github.com/expo/eval-experiments.git not found"
  echo "Please make sure you have the correct access rights"
  echo "and the repository exists."
  exit 1
')
check "specific git error beats generic trailer" "yes" \
  "$(grep -q 'eval-experiments.git not found' <<<"$out" && ! grep -q 'correct access rights' <<<"$out" && echo yes || echo no)"

echo "== settings.json agrees with the arrays =="
if command -v python3 >/dev/null 2>&1 && [[ -f "$SETTINGS" ]]; then
  # enabledPlugins is the declarative half of the same install: if it lists a
  # plugin the script never installs (or vice versa), one of them is wrong.
  drift=$(python3 - "$SETTINGS" <<PY "${AGENT_PLUGINS[@]}"
import json, sys
settings = json.load(open(sys.argv[1]))
declared = set(settings.get("enabledPlugins", {}))
scripted = set(sys.argv[2:])
print(" ".join(sorted(declared ^ scripted)))
PY
)
  check "enabledPlugins == AGENT_PLUGINS" "" "$drift"

  instructions=$(python3 - "$SETTINGS" <<'PY'
import json, sys
config = json.load(open(sys.argv[1])).get("pluginConfigs", {})
print(config.get("cc-plugin-agents-md@builtin", {}).get("options", {}).get("instructionFiles", ""))
PY
)
  check "Claude reads both project guides" "claude-md-and-agents-md" "$instructions"

  expo_paths=$(python3 - "$SETTINGS" <<'PY'
import json, sys
source = json.load(open(sys.argv[1]))['extraKnownMarketplaces']['expo-plugins']['source']
print(' '.join(source['sparsePaths']))
PY
)
  check "Expo keeps the complete plugin and skips the private submodule" ".claude-plugin plugins/expo" "$expo_paths"
  marketplace_args() {
    local m
    local -a AGENT_MARKETPLACES=(expo/skills=expo-plugins cloudflare/skills=cloudflare)
    agent_try() { shift; echo "$*"; }
    eval "$(sed -n '/^    local -a source_args$/,/^    done$/p' "$SCRIPT")"
  }
  check "sparse paths only apply to Expo" \
    "claude plugin marketplace add expo/skills --sparse $expo_paths
claude plugin marketplace add cloudflare/skills" "$(marketplace_args)"

  # Every marketplace an enabled plugin depends on must be declared, or the
  # plugin silently never loads on a fresh box.
  missing=$(python3 - "$SETTINGS" <<'PY'
import json, sys
settings = json.load(open(sys.argv[1]))
known = set(settings.get("extraKnownMarketplaces", {}))
known.add("claude-plugins-official")  # built in, never declared
needed = {p.split("@")[-1] for p in settings.get("enabledPlugins", {})}
print(" ".join(sorted(needed - known)))
PY
)
  check "every enabled marketplace declared" "" "$missing"

  unused=$(python3 - "$SETTINGS" <<'PY'
import json, sys
settings = json.load(open(sys.argv[1]))
known = set(settings.get("extraKnownMarketplaces", {}))
used = {p.split("@")[-1] for p in settings.get("enabledPlugins", {})}
print(" ".join(sorted(known - used)))
PY
)
  check "no marketplace declared but unused" "" "$unused"
else
  echo "  SKIP  settings.json cross-check (needs python3)"
fi

echo "== agent_try signals failure so a fallback can run =="
# The fallback hangs off agent_try's exit status. If it ever goes back to always
# returning 0, marketplace_add_local silently stops being reachable and expo
# quietly breaks again — the exact regression this file exists to catch.
agent_try "ok" true >/dev/null;                       check "returns 0 on success" "0" "$?"
agent_try "dup" bash -c 'echo already installed; exit 1' >/dev/null
check "returns 0 when already present" "0" "$?"
agent_try "bad" bash -c 'echo nope; exit 1' >/dev/null; check "returns 1 on real failure" "1" "$?"

echo "== a failure fixed by a fallback leaves the summary =="
# Reporting a step as FAILED after a fallback repaired it is the same lie as
# reporting success for a step that failed, just pointing the other way.
AGENT_SETUP_FAILURES=()
agent_try "claude marketplace expo/skills" bash -c 'exit 1' >/dev/null || true
agent_try "claude marketplace other/repo"  bash -c 'exit 1' >/dev/null || true
check "both failures recorded" "2" "${#AGENT_SETUP_FAILURES[@]}"
agent_forget_failure "claude marketplace expo/skills"
check "fixed one dropped"      "1" "${#AGENT_SETUP_FAILURES[@]}"
check "the other one kept"     "claude marketplace other/repo" "${AGENT_SETUP_FAILURES[0]}"
agent_forget_failure "claude marketplace other/repo"
check "emptying the list is safe" "" "${AGENT_SETUP_FAILURES[*]-}"

echo "== the fallback is wired in, not just defined =="
check "claude loop falls back"  "yes" \
  "$(grep -q 'marketplace_add_local "${m%%=\*}" claude' "$SCRIPT" && echo yes || echo no)"
check "codex loop falls back"   "yes" \
  "$(grep -q 'marketplace_add_local "${m%%=\*}" codex' "$SCRIPT" && echo yes || echo no)"
# agent_try now returns 1, so an unguarded call under `set -e` would abort the run
# mid-setup — worse than the silence this all started as.
check "plugin loops guard set -e" "2" \
  "$(grep -cE 'agent_try "(claude|codex) plugin \$p" .* \|\| true' "$SCRIPT")"
check "clone skips submodules"  "yes" \
  "$(grep -q 'no-recurse-submodules' "$SCRIPT" && echo yes || echo no)"

echo "== --agent-setup-only parses and stops early =="
# The flag is only useful if it (a) implies --agent-setup, so the step it names
# actually runs, and (b) exits before create_home_dirs — "only" has to mean only.
flags=$(bash -c '
  set -e
  set -- --agent-setup-only          # the parser reads $@, so seed it first
  usage() { :; }
  eval "$(awk "/^INSTALL_AI=\"\"/,/^done\$/" "$0")"
  echo "AGENT_SETUP=$AGENT_SETUP AGENT_SETUP_ONLY=$AGENT_SETUP_ONLY"
' "$SCRIPT" 2>&1) || flags="parse failed: $flags"
check "--agent-setup-only implies --agent-setup" "AGENT_SETUP=1 AGENT_SETUP_ONLY=1" "$flags"

check "only-branch exits before the full run" "yes" \
  "$(awk '/^if \[\[ -n "\$AGENT_SETUP_ONLY" \]\]; then/,/^fi/' "$SCRIPT" | grep -q 'exit 0' && echo yes || echo no)"
# On a box with no Node the CLIs can't be installed, so agent_setup would copy
# settings and skills and then skip every plugin — configured-looking and not
# configured, which is the failure this whole file exists to prevent.
only_branch=$(awk '/^if \[\[ -n "\$AGENT_SETUP_ONLY" \]\]; then/,/^fi/' "$SCRIPT")
check "bare box refused, not half-done" "yes" \
  "$(grep -q 'npm_global_cmd' <<<"$only_branch" && grep -q 'exit 1' <<<"$only_branch" && echo yes || echo no)"
check "refusal names the right flag" "yes" \
  "$(grep -q -- ') --agent-setup"' <<<"$only_branch" && echo yes || echo no)"

check "only-branch runs before create_home_dirs" "yes" \
  "$([[ $(grep -n 'AGENT_SETUP_ONLY" \]\]; then' "$SCRIPT" | tail -1 | cut -d: -f1) -lt \
      $(grep -n '^create_home_dirs' "$SCRIPT" | tail -1 | cut -d: -f1) ]] && echo yes || echo no)"

# The flag is advertised in three places; a flag nobody can discover is a flag
# nobody uses.
check "listed in --help"        "yes" "$(grep -q -- '--agent-setup-only        run ONLY' "$SCRIPT" && echo yes || echo no)"
check "listed in unknown-opt hint" "yes" "$(grep -q -- 'Try: --ai, --pnpm, --agent-setup, --agent-setup-only' "$SCRIPT" && echo yes || echo no)"
check "offered in the failure summary" "yes" "$(grep -q 'RAW_URL) --agent-setup-only' "$SCRIPT" && echo yes || echo no)"

echo ""
echo "== both skill packs restore =="
check "Claude skills copied" "yes" \
  "$(grep -Fq 'copy_skill_pack "$agent_dir/claude/skills" "$HOME/.claude/skills"' "$SCRIPT" && echo yes || echo no)"
check "Codex skills copied" "yes" \
  "$(grep -Fq 'copy_skill_pack "$agent_dir/codex/skills" "$HOME/.codex/skills"' "$SCRIPT" && echo yes || echo no)"
# A skill another installer links in (Orca, npx skills) must be skipped, not
# overwritten, and must not stop the run under set -e.
skill_fixture=$(mktemp -d)
mkdir -p "$skill_fixture/src/plain" "$skill_fixture/src/linked" "$skill_fixture/managed/linked" "$skill_fixture/dest"
echo new > "$skill_fixture/src/plain/SKILL.md"
echo repo > "$skill_fixture/src/linked/SKILL.md"
echo orca > "$skill_fixture/managed/linked/SKILL.md"
ln -s "$skill_fixture/managed/linked" "$skill_fixture/dest/linked"
copy_result=$(
  set -e
  substep() { :; }
  eval "$(sed -n '/^copy_skill_pack() {/,/^}/p' "$SCRIPT")"
  copy_skill_pack "$skill_fixture/src" "$skill_fixture/dest"
  printf '%s|%s|%s' "$(cat "$skill_fixture/dest/plain/SKILL.md")" \
    "$(cat "$skill_fixture/managed/linked/SKILL.md")" "$([ -L "$skill_fixture/dest/linked" ] && echo link)"
)
index_result=$(
  set -e
  export HOME="$skill_fixture"
  substep() { :; }
  eval "$(sed -n '/^install_shared_skill_index() {/,/^}/p' "$SCRIPT")"
  mkdir -p "$HOME/.claude/skills/plain" "$HOME/.agents/skills"
  ln -s "$HOME/managed/linked" "$HOME/.agents/skills/owned"
  printf 'plain\tplain\nabsent\tmissing\nowned\tplain\n' > "$HOME/shared-skills.tsv"
  install_shared_skill_index "$HOME"
  install_shared_skill_index "$HOME"
  [[ -d "$HOME/.agents/skills/plain" && ! -L "$HOME/.agents/skills/absent" ]] &&
    [[ "$(readlink "$HOME/.agents/skills/owned")" == "$HOME/managed/linked" ]] && echo yes
)
check "shared index keeps owned links and skips missing targets" "yes" "$index_result"
rm -rf "$skill_fixture"
check "linked skills left alone, others copied" "new|orca|link" "$copy_result"
check "shared index recreated" "yes" \
  "$(grep -Fq 'done < "$agent_dir/shared-skills.tsv"' "$SCRIPT" && echo yes || echo no)"
missing_shared=$(
  while IFS=$'\t' read -r _ path; do
    target="$ROOT/config/agent/claude/skills/$path"
    [ -d "$target" ] && [ -n "$(find "$target" -name SKILL.md -print -quit)" ] || echo "$path"
  done < "$ROOT/config/agent/shared-skills.tsv"
)
check "shared index targets exist" "" "$missing_shared"
check "retired skills removed before copy" "yes" \
  "$(grep -B1 'cp "$agent_dir/claude/settings.json"' "$SCRIPT" | grep -q 'remove_retired_agent_skills' && echo yes || echo no)"
# A retired path that the repo still ships would delete a live skill on every run.
shipped_retired=$(
  eval "$(sed -n '/^RETIRED_AGENT_SKILL_PATHS=(/,/^)/p' "$SCRIPT")"
  for path in "${RETIRED_AGENT_SKILL_PATHS[@]}"; do
    case "$path" in
      (.claude/skills/*) repo="$ROOT/config/agent/claude/skills/${path#.claude/skills/}" ;;
      (.codex/skills/*) repo="$ROOT/config/agent/codex/skills/${path#.codex/skills/}" ;;
      (.agents/skills/*) grep -q "^${path#.agents/skills/}	" "$ROOT/config/agent/shared-skills.tsv" && echo "$path"; continue ;;
      (*) echo "unexpected: $path"; continue ;;
    esac
    [ ! -e "$repo" ] || echo "$path"
  done
)
check "retired skill paths are not shipped" "" "$shipped_retired"

echo ""
echo "  $pass passed, $fail failed"
[[ $fail -eq 0 ]]
