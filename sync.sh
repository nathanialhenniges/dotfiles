#!/bin/bash
# Sync dotfiles from system into this repo.
#
# Capture direction only: system -> repo. The apply direction is install.sh on
# standard macOS, mini.sh on the Mac mini, and linux-desktop.sh on Linux. Which
# files get captured comes from the selected profile mapping table, so each
# machine writes only its own managed files.
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# shellcheck source=lib/bootstrap.sh
source "$DOTFILES_DIR/lib/bootstrap.sh"

profile=""
prune=false
while [ $# -gt 0 ]; do
  case "$1" in
    --profile)
      [ "$#" -ge 2 ] && [ -n "$2" ] || { echo "error: --profile requires a name" >&2; exit 1; }
      profile="$2"
      shift 2
      ;;
    --prune) prune=true; shift ;;
    -h|--help)
      echo "Usage: ./sync.sh [--profile linux-desktop|mac-mini] [--prune]"
      echo
      echo "Captures this machine's managed dotfiles into the repo. macOS needs"
      echo "no flag. Linux requires --profile; the Mac mini uses --profile mac-mini."
      echo "The server and devbox"
      echo "configs are applied by server-dev.sh and are never captured."
      echo
      echo "The Brewfile merge only runs for the full macOS profile. It only adds;"
      echo "--prune removes reported entries."
      exit 0
      ;;
    *) echo "error: unknown option: $1" >&2; exit 1 ;;
  esac
done

if [ "$profile" = "mac-mini" ] && [ "$prune" = true ]; then
  echo "error: --prune applies only to the full macOS Brewfile sync" >&2
  exit 1
fi

detect_os
mappings="$(mappings_for_os "$profile")" || exit 1

# Lines that must never be committed, matched per-file. Nuxt writes a
# machine-specific telemetry.seed into ~/.nuxtrc on first run; without this
# filter it comes straight back on the next sync after being removed.
#
# ponytail: a case, not an associative array. macOS still ships bash 3.2, which
# has no `declare -A`, so this whole loop was aborting with a syntax error and
# nothing on the Mac had actually been syncing.
strip_pattern_for() {
  case "$1" in
    .nuxtrc) printf '%s' '^telemetry\.seed=' ;;
  esac
}

# Rewrite this machine's home directory back to a literal $HOME, so a file
# captured on the Mac still works on the Ubuntu boxes.
#
# ponytail: one sed over everything, not a per-file rule. Installers append
# absolute paths — `export PATH="/Users/you/.local/bin:$PATH"` — and committed
# as-is they are dead weight on Linux, where that path does not exist. There is
# no case where the literal home prefix is the thing we wanted to record.
# The character class keeps the rewrite off a path that merely starts with the
# home string — /Users/you-old stays put, /Users/you" and /Users/you/bin do not.
portable_filter() {
  sed -e "s|${HOME}\([^A-Za-z0-9_.-]\)|\$HOME\1|g" \
      -e "s|${HOME}\$|\$HOME|g"
}

filter_pattern() { # extended regular expression; awk succeeds even if every line matches
  local pattern=$1
  awk -v p="$pattern" '$0 !~ p'
}

sync_file() { # source destination [strip_pattern]
  local source=$1 destination=$2 pattern=${3:-} staged result
  if grep -Eq '(_authToken=|-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----)' "$source"; then
    echo "error: refusing to sync secrets from $source" >&2
    return 1
  else
    result=$?
    [ "$result" -eq 1 ] || return "$result"
  fi
  mkdir -p "$(dirname "$destination")" || return 1
  staged="$(mktemp "${destination}.tmp.XXXXXX")" || return 1
  if ! (
    set -o pipefail
    if [ -n "$pattern" ]; then
      strip_local "${source##*/}" < "$source" | filter_pattern "$pattern" | portable_filter
    else
      strip_local "${source##*/}" < "$source" | portable_filter
    fi
  ) > "$staged"; then
    rm -- "$staged"
    return 1
  fi
  # Filtering writes a fresh file, so the mode does not come along the way it
  # would with cp. Git tracks the executable bit and install.sh copies it back
  # out, so losing it here would ship ~/.scripts/* unrunnable.
  if { [ ! -x "$source" ] || chmod +x "$staged"; } && mv -f -- "$staged" "$destination"; then
    return 0
  fi
  rm -- "$staged"
  return 1
}

strip_local() { # basename; keeps the marker, drops machine-local lines after it
  case "$1" in
    .zshrc|.zprofile|.profile)
      awk -v m="$LOCAL_MARKER" '{ print } $0 == m { exit }' ;;
    *) cat ;;
  esac
}

marker_missing() { # repo_file home_file; fail closed before first marked install
  grep -qF "$LOCAL_MARKER" "$1" && ! grep -qF "$LOCAL_MARKER" "$2"
}

resolve_link() { # physical path of a symlink target, including relative links
  local link=$1 target parent depth=0
  while [ -L "$link" ]; do
    depth=$((depth + 1))
    [ "$depth" -le 40 ] || return 1
    target=$(readlink "$link") || return 1
    case "$target" in
      /*) link=$target ;;
      *) link="$(dirname "$link")/$target" ;;
    esac
  done
  parent=$(cd -P "$(dirname "$link")" 2>/dev/null && pwd -P) || return 1
  printf '%s/%s\n' "$parent" "${link##*/}"
}

sync_tree() { # source destination [extra rsync options]
  local source=$1 destination=$2 file root link resolved skip_system=false retired
  shift 2
  local option
  for option in "$@"; do
    [ "$option" = "--exclude=.system/" ] && skip_system=true
  done
  root=$(cd -P "$source" && pwd -P) || return 1
  # Older machines and external installers can still have retired skills.
  local -a skip_paths=(-name .DS_Store)
  if [ "$skip_system" = true ]; then
    skip_paths+=(-o -name .system -type d)
  fi
  while IFS=$'\t' read -r retired _; do
    skip_paths+=(-o -path "$source/$retired")
    set -- "$@" "--exclude=/$retired"
  done < "$DOTFILES_DIR/scripts/retired-skills.tsv" || return 1
  # Skill installers (npx skills, acs) keep the real copy in ~/.agents/skills
  # and link it into ~/.claude/skills and ~/.codex/skills, so links into that
  # one directory are followed. rsync -L copies their contents, which never
  # pass through the per-file secret scan below, so scan them here.
  local shared
  shared=$(cd -P "${AGENT_SKILLS_DIR:-$HOME/.agents/skills}" 2>/dev/null && pwd -P) || shared=""
  while IFS= read -r -d '' file; do
    if [ -L "$file" ]; then
      resolved=$(resolve_link "$file") || {
        echo "error: refusing to sync skill tree containing unresolved symlinks" >&2
        return 1
      }
      case "$resolved" in
        "$root"/*) ;;
        "$shared"/*)
          if [ -n "$shared" ] && grep -rEq '(_authToken=|-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----)' "$resolved" 2>/dev/null; then
            echo "error: refusing to sync skill tree containing secret patterns" >&2
            return 1
          fi
          [ -n "$shared" ] || { echo "error: refusing to sync skill tree containing external symlinks" >&2; return 1; } ;;
        *) echo "error: refusing to sync skill tree containing external symlinks" >&2; return 1 ;;
      esac
    elif grep -Eq '(_authToken=|-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----)' "$file" 2>/dev/null; then
      echo "error: refusing to sync skill tree containing secret patterns" >&2
      return 1
    fi
  done < <(find "$source" \( "${skip_paths[@]}" \) -prune -o \( -type f -o -type l \) -print0)
  mkdir -p "$destination"
  rsync -aL --exclude=.DS_Store --exclude=__pycache__/ --exclude='*.pyc' \
    "$@" "$source/" "$destination/"
}

sync_shared_skill_index() { # source destination claude_skills
  local source=$1 destination=$2 claude_skills=$3 entry name target relative existing_index
  local retired="$DOTFILES_DIR/scripts/retired-skills.tsv"
  [ -s "$retired" ] || return 1
  existing_index=$(cat "$destination" 2>/dev/null || true)
  mkdir -p "$(dirname "$destination")"
  {
    # Keep collections captured on other machines; current mappings win.
    [ -z "$existing_index" ] || printf '%s\n' "$existing_index"
    for entry in "$source"/*; do
      [ -e "$entry" ] || [ -L "$entry" ] || continue
      name=${entry##*/}
      if [ -L "$entry" ]; then
        [ -e "$entry" ] || continue # dangling: the skill was removed
        target=$(readlink "$entry")
        case "$target" in
          "$claude_skills"/*) relative=${target#"$claude_skills"/} ;;
          *) continue ;;
        esac
      elif [ -e "$claude_skills/$name" ]; then
        relative=$name
      else
        continue
      fi
      printf '%s\t%s\n' "$name" "$relative"
    done
  } | awk -F '\t' '
    NR == FNR { retired[$1] = 1; next }
    NF == 2 && !($1 in retired) && !($2 in retired) { rows[$1] = $0 }
    END { for (name in rows) print rows[name] }
  ' "$retired" - |
    LC_ALL=C sort > "$destination"
}

echo "Capturing the $OS profile into ${DOTFILES_DIR##*/}/"

synced=0
missing=0
while IFS=: read -r repo_path home_path; do
  [ -n "$repo_path" ] || continue
  if [ ! -f "$HOME/$home_path" ]; then
    echo "  skipped  $home_path (not on this machine)"
    missing=$((missing + 1))
    continue
  fi
  if marker_missing "$DOTFILES_DIR/$repo_path" "$HOME/$home_path"; then
    echo "  skipped  $home_path (install the marked config before syncing local paths)"
    missing=$((missing + 1))
    continue
  fi
  strip_pattern="$(strip_pattern_for "${home_path##*/}")"
  if ! sync_file "$HOME/$home_path" "$DOTFILES_DIR/$repo_path" "$strip_pattern"; then
    exit 1
  fi
  if [ -n "$strip_pattern" ]; then
    echo "  synced   $home_path (filtered)"
  else
    echo "  synced   $home_path"
  fi
  synced=$((synced + 1))
done <<EOF
$mappings
EOF
echo "$synced captured, $missing absent"

# Agent skills are portable across the Mac and Linux dev boxes. Merge instead
# of deleting so one machine cannot erase a skill installed only on another.
if [ "$profile" != "mac-mini" ] && [ -d "$HOME/.claude/skills" ]; then
  # .trash/ and synced/ are acs's own bookkeeping (UUID bucket dirs), not skills.
  if sync_tree "$HOME/.claude/skills" "$DOTFILES_DIR/config/agent/claude/skills" \
    --exclude=.trash/ --exclude=synced/; then
    echo "  synced   .claude/skills"
  else
    echo "  skipped  .claude/skills (contains symlinks or secret patterns)"
  fi
fi
if [ "$profile" != "mac-mini" ] && [ -d "$HOME/.codex/skills" ]; then
  # Canvas Design stays retired from Codex even if an older machine still has it.
  if sync_tree "$HOME/.codex/skills" "$DOTFILES_DIR/config/agent/codex/skills" --exclude=.system/ --exclude=/canvas-design; then
    echo "  synced   .codex/skills (excluding CLI-owned .system)"
  else
    echo "  skipped  .codex/skills (contains symlinks or secret patterns)"
  fi
fi
if [ "$profile" != "mac-mini" ] && [ -d "$HOME/.agents/skills" ]; then
  sync_shared_skill_index "$HOME/.agents/skills" \
    "$DOTFILES_DIR/config/agent/shared-skills.tsv" "$HOME/.claude/skills"
  echo "  synced   .agents/skills index"
fi

if [ "$profile" = "mac-mini" ]; then
  echo "Done! Review changes with: git diff -- profiles/mac-mini/.zshrc config/.local/share/orca-tools"
  exit 0
fi

echo "Skipped .gitconfig and .npmrc; neither installer applies them, so they stay hand-managed"

# Homebrew is macOS-only here; the Ubuntu boxes get their packages from apt in
# server-dev.sh, which has no equivalent lockfile to refresh.
if [ "$OS" != "Darwin" ]; then
  # Say so rather than exiting 0 in silence. A flag that is quietly ignored
  # reads as "ran fine, nothing to prune", which is the opposite of the truth.
  if [ "$prune" = true ]; then
    echo "Note: --prune had nothing to do. The Brewfile is macOS-only and this is $OS."
  fi
  echo "Done! Review changes with: git diff"
  exit 0
fi

# Merge current system into the Brewfile.
#
# ponytail: union, never subtract. A plain `brew bundle dump --force` rewrites
# the Brewfile to whatever this one Mac happens to have right now, so anything
# installed on another machine — or temporarily uninstalled here — silently
# disappears from the repo and never gets reinstalled on a rebuild. Entries are
# only ever added. Remove one by editing the Brewfile by hand.
brewfile="$DOTFILES_DIR/Brewfile"
dump="$(mktemp)" || exit 1
trap 'rm -f "$dump"' EXIT
merged="$(mktemp "${brewfile}.tmp.XXXXXX")" || exit 1
trap 'rm -f "$dump" "$merged"' EXIT

brew bundle dump --force --file="$dump" || exit 1
# `npm link`ed globals are local checkouts, not registry packages. Recording
# them makes a rebuild install whatever unrelated package owns that name
# (acs is a local clone; npm's `acs` is Appcelerator).
if command -v npm >/dev/null 2>&1; then
  npm_root=$(npm root -g)
  while IFS= read -r name; do
    [ -L "$npm_root/$name" ] && sed -i '' "/^npm \"${name//\//\\/}\"/d" "$dump"
  done < <(sed -nE 's/^npm "([^"]+)".*/\1/p' "$dump")
fi
merge_brewfile "$brewfile" "$dump" "$merged" || exit 1
added=$(comm -13 <(LC_ALL=C sort "$brewfile") <(LC_ALL=C sort "$merged") | wc -l | tr -d ' ')
mv -f "$merged" "$brewfile" || exit 1
echo "Brewfile merged ($added added, 0 removed)"

# Because the merge never subtracts, the Brewfile rots silently: an app you
# uninstalled a year ago is still queued for the next machine you build, and
# nothing ever says so. Report it every run; only remove when asked.
orphans="$(mktemp)" || exit 1
trap 'rm -f "$dump" "$merged" "$orphans"' EXIT
if ! brewfile_orphans "$brewfile" > "$orphans"; then
  echo "Could not confirm the installed package inventory. No Brewfile entries were pruned." >&2
  exit 1
fi
orphan_count=$(wc -l < "$orphans" | tr -d ' ')

if [ "$orphan_count" -eq 0 ]; then
  echo "Brewfile is clean: every entry is installed here."
elif [ "$prune" = true ]; then
  pruned="$(mktemp "${brewfile}.tmp.XXXXXX")" || exit 1
  trap 'rm -f "$dump" "$merged" "$orphans" "$pruned"' EXIT
  prune_brewfile "$brewfile" "$pruned" "$orphans" || exit 1
  mv -f "$pruned" "$brewfile" || exit 1
  echo "Brewfile pruned ($orphan_count removed):"
  sed 's/^/    - /' "$orphans"
  echo "  Removed only from the rebuild list. Nothing was uninstalled."
else
  echo
  echo "  $orphan_count Brewfile entr$([ "$orphan_count" -eq 1 ] && echo y || echo ies) not installed on this machine:"
  sed 's/^/    /' "$orphans"
  echo
  echo "  Keep them if you still want them on the next machine you build."
  echo "  Drop them with: ./sync.sh --prune"
fi

echo "Done! Review changes with: git diff"
