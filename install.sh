#!/bin/bash
# Install dotfiles onto a new machine
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$DOTFILES_DIR/config"
OS="$(uname -s)"

# shellcheck source=lib/bootstrap.sh
source "$DOTFILES_DIR/lib/bootstrap.sh"

die() {
  echo "error: $*" >&2
  exit 1
}

apply_macos_dotfiles() (
  set -euo pipefail

  local dry_run="$1" scope="${2:-desktop}"
  local home_dir target source relative mode current index last_index temporary_file
  local changed=0
  local -a parts
  local -a mappings=(
    ".zshrc:.zshrc:644"
    ".zprofile:.zprofile:644"
    ".p10k.zsh:.p10k.zsh:644"
    ".profile:.profile:644"
    ".aliases:.aliases:644"
    ".nuxtrc:.nuxtrc:644"
    ".config/ohmyposh/mrdemonwolf.omp.json:.config/ohmyposh/mrdemonwolf.omp.json:644"
    ".config/ghostty/config:Library/Application Support/com.mitchellh.ghostty/config:644"
    ".scripts/yt-archive-project:.scripts/yt-archive-project:755"
    ".scripts/obs-scenes-backup:.scripts/obs-scenes-backup:755"
    ".local/share/orca-tools/orca-repo-icon.cjs:.local/share/orca-tools/orca-repo-icon.cjs:644"
    ".local/share/orca-tools/repo-icon-prompt.md:.local/share/orca-tools/repo-icon-prompt.md:644"
  )

  mode_of() {
    stat -f '%Lp' "$1" 2>/dev/null || stat -c '%a' "$1"
  }

  [[ "$OS" == "Darwin" ]] || die "--apply-only supports macOS only; use linux-desktop.sh on Ubuntu"
  [[ "$(id -u)" -ne 0 ]] || die "run this as your normal macOS user, never as root"
  [[ -n "${HOME:-}" && "$HOME" == /* && "$HOME" != "/" && -d "$HOME" ]] || die "HOME must be a safe existing absolute path"
  home_dir="$(cd "$HOME" && pwd -P)"

  # Preflight every mapping before writing the first file.
  for mapping in "${mappings[@]}"; do
    [[ "$scope" != orca-tools || "$mapping" == .local/share/orca-tools/* ]] || continue
    IFS=: read -r source relative mode <<< "$mapping"
    source="$CONFIG_DIR/$source"
    [[ -f "$source" && ! -L "$source" ]] || die "missing or unsafe managed source: $source"
    [[ -n "$relative" && "$relative" != /* ]] || die "unsafe destination: $relative"
    case "/$relative/" in
      *"/../"*|*"/./"*) die "unsafe destination: $relative" ;;
    esac

    IFS=/ read -r -a parts <<< "$relative"
    current="$home_dir"
    last_index=$((${#parts[@]} - 1))
    for ((index = 0; index < last_index; index++)); do
      current="$current/${parts[$index]}"
      [[ ! -L "$current" ]] || die "destination path crosses a symbolic link: $current"
      [[ ! -e "$current" || -d "$current" ]] || die "destination parent is not a directory: $current"
    done

    target="$home_dir/$relative"
    [[ ! -L "$target" ]] || die "refusing symbolic-link destination: $target"
    [[ ! -e "$target" || -f "$target" ]] || die "destination is not a regular file: $target"
    [[ ! -L "$target.backup" ]] || die "refusing symbolic-link backup: $target.backup"
    [[ ! -e "$target.backup" || -f "$target.backup" ]] || die "backup is not a regular file: $target.backup"
  done

  if [[ "$scope" == desktop && ( -d "$HOME/.codex" || -d "$HOME/.claude" || -d "$HOME/agent" ) ]]; then
    local -a instruction_args=(--existing-only)
    [[ "$dry_run" != true ]] || instruction_args+=(--dry-run)
    python3 "$DOTFILES_DIR/scripts/apply-agent-instructions.py" "${instruction_args[@]}"
  fi

  for mapping in "${mappings[@]}"; do
    [[ "$scope" != orca-tools || "$mapping" == .local/share/orca-tools/* ]] || continue
    IFS=: read -r source relative mode <<< "$mapping"
    source="$CONFIG_DIR/$source"
    target="$home_dir/$relative"

    if [[ -f "$target" ]] && cmp -s "$source" "$target" && [[ "$(mode_of "$target")" == "$mode" ]]; then
      echo "Already current $target"
      continue
    fi

    if [[ "$dry_run" == "true" ]]; then
      echo "Would apply $target"
      continue
    fi

    if [[ -f "$target" ]]; then
      if [[ -e "$target.backup" ]]; then
        echo "Kept existing $target.backup (original preserved)"
      else
        cp -p "$target" "$target.backup"
        echo "Backed up $target -> $target.backup"
      fi
    fi

    mkdir -p "$(dirname "$target")"
    temporary_file="$(mktemp "${target}.tmp.XXXXXX")"
    copy_preserving_local "$source" "$target" "$temporary_file"
    chmod "$mode" "$temporary_file"
    mv -f "$temporary_file" "$target"
    echo "Applied $target"
    changed=$((changed + 1))
  done

  if [[ "$dry_run" == "true" ]]; then
    echo "Dry run complete. No files changed."
  elif ((changed == 0)); then
    echo "macOS dotfiles are already current."
  else
    echo "Applied $changed macOS dotfile(s). Restart your terminal to verify them."
  fi
)

apply_only=false
apply_scope=desktop
dry_run=false
orca_themes_only=false
orca_server_only=false
orca_server=false
orca_tunnels_only=false
android_tools_only=false
android_tools=false
for argument in "$@"; do
  case "$argument" in
    --apply-only) apply_only=true ;;
    --orca-tools-only) apply_only=true; apply_scope=orca-tools ;;
    --orca-themes-only) orca_themes_only=true ;;
    --orca-server-only) orca_server_only=true ;;
    --orca-server) orca_server=true ;;
    --orca-tunnels-only) orca_tunnels_only=true ;;
    --android-tools-only) android_tools_only=true ;;
    --android-tools) android_tools=true ;;
    --dry-run) dry_run=true ;;
    -h|--help)
      echo "Usage: ./install.sh [--orca-server] [--android-tools] | --apply-only | --orca-tools-only | --orca-themes-only | --orca-server-only | --orca-tunnels-only | --android-tools-only [--dry-run]"
      exit 0
      ;;
    *) die "unknown option: $argument" ;;
  esac
done

if [[ "$orca_tunnels_only" == true ]]; then
  [[ "$OS" == Darwin ]] || die 'Orca tunnels are the Mac client side; run them on the laptop'
  [[ "$apply_only" == false && "$orca_themes_only" == false && "$orca_server_only" == false && "$orca_server" == false && "$android_tools_only" == false && "$android_tools" == false ]] || die '--orca-tunnels-only cannot be combined with another setup option'
  if [[ "$dry_run" == true ]]; then
    exec bash "$DOTFILES_DIR/scripts/orca-tunnels.sh" install --dry-run
  fi
  exec bash "$DOTFILES_DIR/scripts/orca-tunnels.sh" install
fi

if [[ "$android_tools_only" == true || "$android_tools" == true ]]; then
  [[ "$OS" == Darwin ]] || die 'Android tools setup supports macOS only'
  [[ "$apply_only" == false && "$orca_themes_only" == false && "$orca_server_only" == false ]] || die 'Android tools cannot be combined with another targeted setup'
fi
if [[ "$android_tools_only" == true ]]; then
  [[ "$android_tools" == false && "$orca_server" == false ]] || die '--android-tools-only cannot be combined with full-install options'
  if [[ "$dry_run" == true ]]; then
    exec bash "$DOTFILES_DIR/scripts/setup-android-tools.sh" --dry-run
  fi
  exec bash "$DOTFILES_DIR/scripts/setup-android-tools.sh"
fi

if [[ "$orca_server_only" == true || "$orca_server" == true ]]; then
  [[ "$OS" == Darwin ]] || die 'use server-dev.sh --orca-server on Linux'
  [[ "$apply_only" == false && "$orca_themes_only" == false ]] || die 'Orca server setup cannot be combined with apply-only or themes-only'
fi
if [[ "$orca_server_only" == true ]]; then
  if [[ "$dry_run" == true ]]; then
    exec bash "$DOTFILES_DIR/scripts/setup-orca-server.sh" --dry-run
  fi
  exec bash "$DOTFILES_DIR/scripts/setup-orca-server.sh"
fi

if [[ "$orca_themes_only" == true ]]; then
  [[ "$apply_only" == false ]] || die '--orca-themes-only cannot be combined with --apply-only'
  if [[ "$dry_run" == true ]]; then
    exec bash "$DOTFILES_DIR/scripts/install-orca-themes.sh" --dry-run
  fi
  exec bash "$DOTFILES_DIR/scripts/install-orca-themes.sh"
fi

if [[ "$dry_run" == "true" && "$apply_only" != "true" ]]; then
  die "--dry-run is available only with --apply-only"
fi
if [[ "$apply_only" == "true" ]]; then
  apply_macos_dotfiles "$dry_run" "$apply_scope"
  exit $?
fi

# Install platform-specific packages
if [[ "$OS" == "Darwin" ]]; then
  # macOS: Install Homebrew if missing
  if ! command -v brew &>/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Apple Silicon at /opt/homebrew, Intel at /usr/local
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  bash "$DOTFILES_DIR/scripts/setup-rust.sh" || die "Rust setup failed"

  # Install packages from Brewfile
  brew bundle --file="$DOTFILES_DIR/Brewfile" || die "Homebrew bundle failed"

  # Use Homebrew's supported Python rather than the macOS system interpreter.
  python="$(brew --prefix python@3.13)/bin/python3.13"
  "$python" -c 'import sys; assert sys.version_info >= (3, 12)' || die "claude-swap requires Python 3.12+"
  if pipx runpip claude-swap show claude-swap >/dev/null 2>&1; then
    echo "claude-swap already installed; use update.sh to upgrade it."
  else
    pipx install --python "$python" claude-swap || die "claude-swap installation failed"
  fi
else
  # Linux/Codespaces: Install essentials via apt
  sudo apt update && sudo apt install -y zsh git curl wget fzf python3
fi

# Install Oh My Zsh if missing
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Install Oh My Zsh plugins
git clone https://github.com/Aloxaf/fzf-tab ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/fzf-tab 2>/dev/null
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions 2>/dev/null
git clone https://github.com/zsh-users/zsh-syntax-highlighting ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting 2>/dev/null

# Copy dotfiles (with backup of existing files)
while IFS= read -r -d '' file; do
  relative="${file#$CONFIG_DIR/}"
  [[ "$OS" == Darwin || "$relative" != .local/share/orca-tools/* ]] || continue

  # Ghostty stores config in Application Support on macOS
  if [[ "$relative" == ".config/ghostty/"* && "$OS" == "Darwin" ]]; then
    target="$HOME/Library/Application Support/com.mitchellh.ghostty/${relative#.config/ghostty/}"
  else
    target="$HOME/$relative"
  fi

  # Never overwrite an existing .backup — a second run would otherwise copy the
  # dotfiles-managed file over the pristine pre-dotfiles original, destroying
  # the only record of what was on the machine before.
  if [ -f "$target" ]; then
    if [ -e "$target.backup" ]; then
      echo "Kept existing $target.backup (original preserved)"
    else
      cp "$target" "$target.backup" || die "Could not back up $target"
      echo "Backed up $target → $target.backup"
    fi
  fi
  mkdir -p "$(dirname "$target")" || die "Could not create directory for $target"
  temporary_file="$(mktemp "${target}.tmp.XXXXXX")" || die "Could not stage $target"
  if ! copy_preserving_local "$file" "$target" "$temporary_file" ||
     ! mv -f "$temporary_file" "$target"; then
    rm -- "$temporary_file"
    die "Could not install $target"
  fi
  echo "Installed $target"
done < <(find "$CONFIG_DIR" -type f -not -path "$CONFIG_DIR/server/*" -print0)

# Make scripts executable
if [ -d "$HOME/.scripts" ]; then
  chmod +x "$HOME/.scripts/"*
  echo "Made ~/.scripts/* executable"
fi

# Load Homebrew paths so fnm is available
# shellcheck source=/dev/null
source ~/.zprofile 2>/dev/null

# Install latest Node.js via fnm and set as default
if command -v fnm &>/dev/null; then
  fnm install --latest
  fnm default "$(fnm ls | head -1 | awk '{print $2}')"
  echo "Node.js $(node --version) installed and set as default via fnm"
fi

python3 "$DOTFILES_DIR/scripts/apply-agent-instructions.py" || die 'Agent instruction setup failed'

if [[ "$orca_server" == true ]]; then
  bash "$DOTFILES_DIR/scripts/setup-orca-server.sh" || die 'Orca server setup failed'
fi
if [[ "$android_tools" == true ]]; then
  bash "$DOTFILES_DIR/scripts/setup-android-tools.sh" || die 'Android tools setup failed'
fi

echo "Done! Restart your terminal to apply changes."
