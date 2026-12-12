#!/bin/bash
# Shared bootstrap helpers, sourced by server.sh and server-dev.sh.
# No `set -e` here — callers own their own error handling.

log()     { echo "==> $*"; }
substep() { echo "    $*"; }

LOCAL_MARKER='# ---8<--- LOCAL ---8<---'

read_local_block() {
  local file=$1
  [ -f "$file" ] && grep -qF "$LOCAL_MARKER" "$file" || return 0
  awk -v m="$LOCAL_MARKER" 'found { print } $0 == m { found = 1 }' "$file"
}

copy_preserving_local() {
  local source=$1 target=$2 destination=$3
  if [ -f "$target" ] && grep -qF "$LOCAL_MARKER" "$source" && grep -qF "$LOCAL_MARKER" "$target"; then
    awk -v m="$LOCAL_MARKER" '{ print } $0 == m { exit }' "$source" > "$destination" || return 1
    read_local_block "$target" >> "$destination"
  else
    cp "$source" "$destination"
  fi
}

# Sets global OS to the kernel name (Darwin / Linux).
detect_os() { OS="$(uname -s)"; }

# Managed dotfiles as `repo_path:home_path`, one per line.
#
# These mirror the mapping tables inside install.sh (macOS) and
# linux-desktop.sh (Linux), which own the apply direction. sync.sh reads them
# for the capture direction, so the two stay exact inverses: a file the
# installer writes is a file sync reads back, and nothing else is captured.
#
# ponytail: the data lives in one place, not three. The apply tables cannot be
# shared outright without editing two security-hardened scripts, so
# tests/test_sync_mappings.sh fails if these ever drift from the real ones.
#
# .gitconfig and .npmrc are deliberately absent. Neither installer applies them,
# and sync must not push a personal identity file to a public repo.
macos_mappings() {
  cat <<'EOF'
config/.zshrc:.zshrc
config/.zprofile:.zprofile
config/.p10k.zsh:.p10k.zsh
config/.profile:.profile
config/.aliases:.aliases
config/.nuxtrc:.nuxtrc
config/.config/ohmyposh/mrdemonwolf.omp.json:.config/ohmyposh/mrdemonwolf.omp.json
config/.config/ghostty/config:Library/Application Support/com.mitchellh.ghostty/config
config/.scripts/yt-archive-project:.scripts/yt-archive-project
config/.scripts/obs-scenes-backup:.scripts/obs-scenes-backup
config/.local/share/orca-tools/orca-repo-icon.cjs:.local/share/orca-tools/orca-repo-icon.cjs
config/.local/share/orca-tools/repo-icon-prompt.md:.local/share/orca-tools/repo-icon-prompt.md
EOF
}

mac_mini_mappings() {
  cat <<'EOF'
profiles/mac-mini/.zshrc:.zshrc
config/.local/share/orca-tools/orca-repo-icon.cjs:.local/share/orca-tools/orca-repo-icon.cjs
config/.local/share/orca-tools/repo-icon-prompt.md:.local/share/orca-tools/repo-icon-prompt.md
EOF
}

linux_mappings() {
  cat <<'EOF'
profiles/linux-desktop/.zshrc:.zshrc
profiles/linux-desktop/.aliases:.aliases
profiles/linux-desktop/.config/ghostty/config:.config/ghostty/config
config/.config/ohmyposh/mrdemonwolf.omp.json:.config/ohmyposh/mrdemonwolf.omp.json
EOF
}

# mappings_for_os [PROFILE]
#
# Echoes the mapping table for the running OS. Linux needs PROFILE spelled out,
# because two very different kinds of Linux box read this repo: the desktop
# profile above, and the server/devbox profile that server-dev.sh applies from
# config/server as a whole directory.
#
# ponytail: an explicit flag, not a heuristic. Guessing "desktop or server?"
# from the environment is the kind of check that is right until the day it is
# not, and being wrong here means capturing a devbox's shell config over the
# desktop profile — a mess to unpick from a diff you were not expecting.
# config/server is applied wholesale by server.sh and is not captured at all.
mappings_for_os() {
  local profile="${1:-}"
  case "$(uname -s)" in
    Darwin)
      case "$profile" in
        '') macos_mappings ;;
        mac-mini) mac_mini_mappings ;;
        *) echo "error: unknown profile: $profile" >&2; return 1 ;;
      esac
      ;;
    Linux)
      case "$profile" in
        linux-desktop) linux_mappings ;;
        '')
          echo "error: on Linux, name the profile: sync.sh --profile linux-desktop" >&2
          echo "       (server and devbox configs are applied by server-dev.sh, not captured)" >&2
          return 1
          ;;
        *) echo "error: unknown profile: $profile" >&2; return 1 ;;
      esac
      ;;
    *) echo "error: unsupported platform: $(uname -s)" >&2; return 1 ;;
  esac
}

# brewfile_orphans BREWFILE
#
# Prints every Brewfile entry that is not installed on this machine, one per
# line, verbatim. The counterpart to merge_brewfile: the merge never removes,
# so without this the file only ever grows and quietly rots.
#
# ponytail: reports, never deletes. A Brewfile is a rebuild wishlist, not an
# inventory — an entry missing here is often deliberate (an app you want on the
# next machine but not this one). Only the human knows which, so sync.sh prints
# the list and --prune is a separate, explicit keystroke.
#
# A category whose query tool is absent is skipped entirely rather than reported
# as orphaned. Without that, running on a box with no `code` on PATH would call
# all 42 VS Code extensions dead and invite you to delete every one of them.
brewfile_orphans() {
  local brewfile=$1
  local installed name short entry

  # brew is a hard requirement; without it nothing can be judged installed and
  # reporting every entry as an orphan would be actively dangerous.
  command -v brew >/dev/null 2>&1 || return 1

  # ponytail: explicit rm, not `trap ... RETURN`. A RETURN trap fires in the
  # caller's scope once this returns, so prune_brewfile blew up on an unbound
  # $installed under `set -u` — a leak that only shows when someone composes
  # the two functions.
  installed="$(mktemp)" || return 1

  if ! (
    set -o pipefail
    brew list --formula | sed 's/^/formula /' || exit 1
    brew list --cask | sed 's/^/cask /' || exit 1
    if command -v code >/dev/null 2>&1; then
      code --list-extensions | tr 'A-Z' 'a-z' | sed 's/^/vscode /' || exit 1
    fi
    if command -v mas >/dev/null 2>&1; then
      mas list | awk '{print "mas " $1}' || exit 1
    fi
    if command -v npm >/dev/null 2>&1; then
      npm ls -g --depth=0 --parseable |
        awk -F/ 'NR>1 {print "npm " ($(NF-1) ~ /^@/ ? $(NF-1) "/" $NF : $NF)}' || exit 1
    fi
  ) > "$installed"; then
    rm -f "$installed"
    return 1
  fi

  while IFS= read -r entry; do
    case "$entry" in
      # Taps are pulled in by the formulae that need them, never "missing".
      tap\ *|''|'#'*) continue ;;
      brew\ *)   name=$(printf '%s' "$entry" | sed 's/^brew "//; s/".*//');   short="formula ${name##*/}" ;;
      cask\ *)   name=$(printf '%s' "$entry" | sed 's/^cask "//; s/".*//');   short="cask ${name##*/}" ;;
      vscode\ *) name=$(printf '%s' "$entry" | sed 's/^vscode "//; s/".*//' | tr 'A-Z' 'a-z'); short="vscode $name" ;;
      mas\ *)    command -v mas  >/dev/null 2>&1 || continue
                 short="mas $(printf '%s' "$entry" | sed 's/.*id: *//')" ;;
      npm\ *)    command -v npm  >/dev/null 2>&1 || continue
                 short="npm $(printf '%s' "$entry" | sed 's/^npm "//; s/".*//')" ;;
      *) continue ;;
    esac
    case "$short" in
      "vscode "*) command -v code >/dev/null 2>&1 || continue ;;
    esac
    grep -Fxq "$short" "$installed" || printf '%s\n' "$entry"
  done < "$brewfile"

  rm -f "$installed"
}

# prune_brewfile BREWFILE OUT
#
# Writes BREWFILE to OUT with every orphaned entry removed. Only ever called
# behind an explicit --prune; sync.sh's default is to report and change nothing.
prune_brewfile() {
  local brewfile=$1 out=$2 orphans=${3:-} generated='' result=0
  if [ -z "$orphans" ]; then
    orphans="$(mktemp)" || return 1
    generated=yes
    brewfile_orphans "$brewfile" > "$orphans" || result=1
  fi
  if [ "$result" -eq 0 ]; then
    awk 'FILENAME == ARGV[1] { orphan[$0] = 1; next } !($0 in orphan)' \
      "$orphans" "$brewfile" > "$out" || result=1
  fi
  if [ -n "$generated" ]; then rm -f "$orphans"; fi
  return "$result"
}

# merge_brewfile EXISTING DUMP OUT
#
# Union a `brew bundle dump` into an existing Brewfile. Entries are only ever
# added — anything already recorded survives even when this machine no longer
# has it installed.
#
# ponytail: the obvious version is `brew bundle dump --force` straight over the
# Brewfile, and it quietly deletes. The repo describes every machine; the dump
# describes the one you happen to be sitting at. Run it on a Mac that never had
# Raycast and Raycast is gone from the rebuild list forever, with nothing in the
# diff to explain why. To drop an entry, edit the Brewfile by hand.
merge_brewfile() {
  local existing=$1 dump=$2 out=$3
  local keys grouped entry key kind

  # Key = the entry minus its trailing options, so `tap "x"` and
  # `tap "x", trusted: true` are one entry and the recorded form wins.
  keys="$(mktemp)"
  sed -E 's/^([a-z]+ "[^"]*").*/\1/' "$existing" | grep -E '^[a-z]+ "' > "$keys"

  cp "$existing" "$out"
  while IFS= read -r entry; do
    case "$entry" in ''|'#'*) continue ;; esac
    key="$(printf '%s\n' "$entry" | sed -E 's/^([a-z]+ "[^"]*").*/\1/')"
    grep -Fxq "$key" "$keys" && continue
    printf '%s\n' "$entry" >> "$out"
    printf '%s\n' "$key" >> "$keys"
  done < "$dump"
  rm -f "$keys"

  # Regroup so an added line lands with its own kind instead of at the bottom,
  # where it would churn every later diff. Anything that is not one of the six
  # known kinds is preserved verbatim at the end rather than dropped.
  #
  # LC_ALL=C is not decoration. Collation is locale-dependent: under en_US.UTF-8
  # `sort` reads `docker-compose` before `docker`, under C it is the other way
  # around. Without it the Brewfile reorders depending on which machine — or
  # even which shell — ran the sync, and the Mac and the Linux desktop rewrite
  # each other's ordering forever with a diff that never means anything.
  grouped="$(mktemp)"
  for kind in tap brew cask mas npm vscode; do
    { grep -E "^${kind} " "$out" || true; } | LC_ALL=C sort -u
  done > "$grouped"
  { grep -vE '^(tap|brew|cask|mas|npm|vscode) |^[[:space:]]*$' "$out" || true; } >> "$grouped"
  mv -f "$grouped" "$out"
}

# Install base packages. macOS via Homebrew (installed if missing), Linux via apt.
install_base_packages() {
  log "Installing packages..."
  if [[ "$OS" == "Darwin" ]]; then
    if ! command -v brew &>/dev/null; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      # Apple Silicon at /opt/homebrew, Intel at /usr/local
      if [[ -f /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -f /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi
    fi
    brew install zsh git curl wget fzf
  else
    sudo apt update && sudo apt install -y zsh git curl wget fzf unzip
  fi
}

install_oh_my_zsh() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    log "Installing Oh My Zsh..."
    RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
}

install_zsh_plugins() {
  log "Installing Oh My Zsh plugins..."
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  git clone https://github.com/Aloxaf/fzf-tab "$custom/plugins/fzf-tab" 2>/dev/null || true
  git clone https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions" 2>/dev/null || true
  git clone https://github.com/zsh-users/zsh-syntax-highlighting "$custom/plugins/zsh-syntax-highlighting" 2>/dev/null || true
}

install_oh_my_posh() {
  if ! command -v oh-my-posh &>/dev/null; then
    log "Installing Oh My Posh..."
    if [[ "$OS" == "Darwin" ]]; then
      brew install jandedobbeleer/oh-my-posh/oh-my-posh
    else
      curl -s https://ohmyposh.dev/install.sh | bash -s
    fi
  fi
}

# copy_configs <source_dir> — copy every file under source_dir into $HOME,
# preserving relative paths, backing up any existing target first.
copy_configs() {
  local src="$1"
  log "Installing configs from ${src#"$HOME"/}..."
  local file relative target
  while IFS= read -r -d '' file; do
    relative="${file#"$src"/}"
    target="$HOME/$relative"
    # Never overwrite an existing .backup. The copy was unconditional, so the
    # SECOND run backed up the dotfiles-managed file over the pristine
    # pre-dotfiles original — silently destroying the only copy of whatever was
    # on the box before, at the exact moment you were most likely to want it.
    # A backup that only survives until the next run is not a backup.
    if [[ -f "$target" ]]; then
      if [[ -e "$target.backup" ]]; then
        substep "Kept existing $target.backup (original preserved)"
      else
        cp "$target" "$target.backup"
        substep "Backed up $target -> $target.backup"
      fi
    fi
    mkdir -p "$(dirname "$target")"
    cp "$file" "$target"
    substep "Installed $target"
  done < <(find "$src" -type f -print0)
}

set_default_shell() {
  if [[ "$SHELL" != *"zsh"* ]]; then
    log "Changing default shell to zsh..."
    local zsh_path
    zsh_path="$(command -v zsh)"
    # Unprivileged chsh authenticates the caller through PAM, which fails for a
    # cloud account created with --disabled-password. That is the normal state
    # of a freshly provisioned server user, so the plain call always loses
    # there. sudo chsh edits /etc/passwd directly and does not prompt.
    chsh -s "$zsh_path" 2>/dev/null || sudo chsh -s "$zsh_path" "$(id -un)"
  fi
}
