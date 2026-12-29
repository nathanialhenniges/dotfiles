#!/bin/bash
# Bootstrap a remote Linux dev server: clean zsh env + dev tooling.
# Installs everything server.sh does, plus fnm/Node, Docker, and dev CLIs
# (gh, direnv, bun, build-essential, jq, eza, btop).
#
# ⚠️  THIS SCRIPT DOES NOT HARDEN THE MACHINE.
#
#     It does not touch sshd, does not configure a firewall, does not install
#     fail2ban, does not apply sysctl hardening, and does not enable unattended
#     security upgrades. Run on a bare internet-facing host it will leave
#     password SSH enabled and every port open. It installs Docker, whose
#     published ports bypass a host firewall even when one is present.
#
#     That is deliberate, not an oversight. This is a dotfiles repo: shell
#     config, editor config, dev tooling. Deciding who can reach a server is
#     server devops, it belongs with the infrastructure code that owns those
#     machines, and it does not belong in a public repo. Hardening used to live
#     here and was moved out.
#
#     Use this on a box that is ALREADY secured — behind a VPN, a bastion, a
#     cloud security group, or provisioned by something that hardened it first.
#     For a machine reachable from the internet, provision it with a tool that
#     hardens before it installs, and then let this handle the dev environment.
#
# Usage:
#   bash <(curl -fsSL .../server-dev.sh)                       # dev environment
#   bash <(curl -fsSL .../server-dev.sh) --ai                  # also install Claude Code + Codex CLIs
#   bash <(curl -fsSL .../server-dev.sh) --pnpm                # also install pnpm
#   bash <(curl -fsSL .../server-dev.sh) --agent-setup         # +CLIs, plugins, skills, settings, Jira MCP
#   bash <(curl -fsSL .../server-dev.sh) --chrome              # headless Chrome/Chromium for browser automation
#
# (When piping via process substitution, flags go after the closing paren.)
#
# pipefail matters more here than anywhere else in this repo: almost every
# install step is `curl ... | sudo tee` or `curl ... | bash`. With `set -e`
# alone a pipeline reports the status of its LAST command, so a 404 or a DNS
# blip on the curl still exits 0 — tee cheerfully writes an empty keyring and
# bash cheerfully runs an empty script. The run then continues and fails much
# later somewhere unrelated.
set -e
set -o pipefail

REPO_URL="https://github.com/nathanialhenniges/dotfiles.git"
RAW_URL="https://raw.githubusercontent.com/nathanialhenniges/dotfiles/main/server-dev.sh"
DOTFILES_DIR="$HOME/dotfiles"

# Parse flags.
# Help text is embedded, not scraped from "$0" — under the documented
# `bash <(curl ...)` invocation $0 is a /dev/fd pipe that is already consumed,
# so self-grepping printed nothing at all.
usage() {
  cat <<'USAGE'
server-dev.sh — bootstrap a Linux dev server: zsh env + dev tooling.

THIS SCRIPT DOES NOT HARDEN THE MACHINE. No sshd changes, no firewall, no
fail2ban, no sysctl, no unattended upgrades. On a bare internet-facing host it
leaves password SSH on and every port open, and it installs Docker, whose
published ports bypass a host firewall even where one exists.

That is deliberate. This is a dotfiles repo — shell config, editor config, dev
tooling. Who can reach a server is server devops; it belongs with the
infrastructure code that owns those machines, not in a public dotfiles repo.
Hardening used to live here and was moved out.

Run this on a box that is ALREADY secured: behind a VPN, a bastion, a cloud
security group, or provisioned by something that hardened it first.

Usage:
  bash <(curl -fsSL .../server-dev.sh) [flags]

Flags:
  --ai                      install Claude Code + Codex, claude-swap (+ bubblewrap)
  --pnpm                    install pnpm
  --agent-setup             implies --ai; also installs plugins into both CLIs,
                            skill packs/index, curated settings, and pre-registers
                            the Atlassian (Jira) MCP
  --agent-setup-only        run ONLY the --agent-setup step on a box this script
                            already provisioned — no apt, no Docker, no shell
                            changes. For re-running plugin installs that failed
                            (the run prints which ones) without a full rebuild.
  --extras                  install ncdu, gnupg, ffmpeg, rclone, yt-dlp, fastfetch,
                            AWS CLI, Terraform, and act (best-effort)
  --docs                    run unminimize (adds standard Ubuntu Server packages)
  --playwright              install Chromium + WebKit, Linux libraries, Xvfb + xauth
  --php                     install PHP CLI, Composer, and test extensions
  --chrome                  install system Chrome/Chromium for browser MCP tools
  --orca-server             install Orca's private headless runtime + user service
  -h, --help                show this help

Always applied: dev toolchain (fnm + latest LTS Node, Docker, gh, direnv, bun,
build-essential, Python + venv, ripgrep, ShellCheck, zip, jq, eza, btop),
plus ~/Developer, ~/Library, and ~/Downloads.
Extra CLIs and unminimize are opt-in; existing packages are never removed.
(--agent-setup-only skips all of that by design.)
USAGE
}

INSTALL_AI=""
INSTALL_PNPM=""
AGENT_SETUP=""
AGENT_SETUP_ONLY=""
INSTALL_CHROME=""
INSTALL_PLAYWRIGHT=""
INSTALL_PHP=""
INSTALL_EXTRAS=""
INSTALL_DOCS=""
INSTALL_ORCA=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --ai)          INSTALL_AI=1; shift ;;
    --pnpm)        INSTALL_PNPM=1; shift ;;
    --agent-setup) AGENT_SETUP=1; shift ;;
    # Implies --agent-setup: asking for only that step is asking for that step.
    --agent-setup-only) AGENT_SETUP=1; AGENT_SETUP_ONLY=1; shift ;;
    --chrome)      INSTALL_CHROME=1; shift ;;
    --playwright)  INSTALL_PLAYWRIGHT=1; shift ;;
    --php)         INSTALL_PHP=1; shift ;;
    --extras)      INSTALL_EXTRAS=1; shift ;;
    --docs)        INSTALL_DOCS=1; shift ;;
    --orca-server) INSTALL_ORCA=1; shift ;;
    -h|--help)     usage; exit 0 ;;
    --hostname|--hostname=*|--no-firewall)
      # Moved out with the hardening. Fail loudly rather than silently ignoring
      # a flag someone's muscle memory (or an old script) still passes — being
      # quietly dropped is how you end up believing a box was hardened.
      echo "$1 was removed from server-dev.sh — hostname and firewall are now" >&2
      echo "handled by the provisioning script that hardens the box, not by" >&2
      echo "dotfiles. This script installs the dev environment only." >&2
      exit 1 ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Try: --ai, --pnpm, --agent-setup, --agent-setup-only, --chrome, --playwright, --php, --extras, --docs, --orca-server, --help" >&2
      exit 1 ;;
  esac
done

echo "==> Dev server bootstrap starting..."

# Clone dotfiles repo (skip if already exists) — must happen before we can
# source the shared bootstrap lib below.
if [[ -d "$DOTFILES_DIR" ]]; then
  echo "==> Dotfiles repo already exists, pulling latest..."
  git -C "$DOTFILES_DIR" pull
else
  echo "==> Cloning dotfiles repo..."
  git clone "$REPO_URL" "$DOTFILES_DIR"
fi

# shellcheck source=lib/bootstrap.sh
source "$DOTFILES_DIR/lib/bootstrap.sh"

# ── Dev additions (Linux only) ───────────────────────────────────────────────

create_home_dirs() {
  log "Creating home directories..."
  mkdir -p "$HOME/Developer" "$HOME/Library" "$HOME/Downloads"
  substep 'Home directories Developer, Library, and Downloads ready'
}

# Oracle VCN subnets hand out an IPv6 address AND a default IPv6 route on
# networks that have no actual IPv6 transit. Every client then believes IPv6
# works: DNS returns AAAA first, the connection goes nowhere, and there is no
# error — just a stall.
#
# curl survives on Happy Eyeballs, which is why the box looks fine. bun does
# not: `bun install` sits at "Resolving dependencies" forever, on every repo,
# with node_modules never appearing. Diagnosed on chi-01 — `bun -e 'fetch(...)'`
# by hostname hung, the same fetch to a literal IP returned 200, and
# `curl -6` to the registry returned 000.
#
# The fix is one glibc precedence line: prefer IPv4-mapped addresses. Guarded
# on IPv6 being both present and dead, so it is a no-op on a box with working
# IPv6 and on a box with none at all.
#
# Runs before anything installs, since apt and every curl below benefit too.
prefer_ipv4_if_v6_is_dead() {
  ip -6 route show default 2>/dev/null | grep . >/dev/null || return 0
  if curl -6 -sS --max-time 6 -o /dev/null https://registry.npmjs.org/ 2>/dev/null; then
    return 0
  fi
  grep -qs '^precedence ::ffff:0:0/96  100' /etc/gai.conf && return 0
  log "IPv6 route present but not working — preferring IPv4"
  echo 'precedence ::ffff:0:0/96  100' | sudo tee -a /etc/gai.conf >/dev/null
  substep "added precedence line to /etc/gai.conf (bun install hangs without it)"
}

install_dev_packages() {
  log "Installing dev packages..."
  sudo apt update
  sudo apt-get install -y --no-install-recommends \
    build-essential pkg-config libssl-dev curl ca-certificates python3 python3-venv ripgrep shellcheck zip jq direnv btop
  # eza only ships in newer Ubuntu (24.04+) repos — tolerate its absence.
  sudo apt-get install -y --no-install-recommends eza || substep "eza not in apt, skipping"

  # GitHub CLI via GitHub's official apt repo (not in default repos).
  if ! command -v gh &>/dev/null; then
    substep "Adding GitHub CLI apt repo..."
    sudo mkdir -p -m 755 /etc/apt/keyrings
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt update
    sudo apt-get install -y --no-install-recommends gh
  fi
}

# Parity with the MacBook Brewfile. Everything in here is best-effort by design:
# these are conveniences, and a GitHub release 404 or an upstream rename must not
# be able to abort a provisioning run. That failure mode is not hypothetical — a
# single `cd` error once took down the entire toolchain after hardening had
# already completed, and the box looked finished.
#
# Deliberately NOT here: ansible. chi-01 must never enter the Ansible inventory,
# and putting the tool on the box invites the no---limit run that rule exists to
# prevent. It stays on the laptop.
install_extra_clis() {
  log "Installing extra CLIs..."

  # ncdu, gnupg and ffmpeg are straightforward. rclone's apt build lags brew's
  # by a lot, but handles S3/R2/Drive fine, and the repo already carries two
  # unpinned `curl | bash` root fetches without needing a third.
  sudo apt install -y ncdu gnupg ffmpeg rclone || substep "some apt extras failed, continuing"

  local deb_arch tmp
  deb_arch="$(dpkg --print-architecture)"   # arm64 | amd64

  # yt-dlp: apt's build is over a year stale, and yt-dlp breaks every time
  # YouTube changes something — a stale one is a broken one. The official binary
  # updates itself with `yt-dlp -U`.
  if ! command -v yt-dlp &>/dev/null; then
    substep "Installing yt-dlp..."
    local ytdlp_asset="yt-dlp_linux"
    [[ "$deb_arch" == "arm64" ]] && ytdlp_asset="yt-dlp_linux_aarch64"
    if sudo curl -fsSL "https://github.com/yt-dlp/yt-dlp/releases/latest/download/${ytdlp_asset}" \
         -o /usr/local/bin/yt-dlp; then
      sudo chmod +x /usr/local/bin/yt-dlp
    else
      substep "yt-dlp download failed, skipping"
    fi
  fi

  # fastfetch is not packaged for noble at all.
  if ! command -v fastfetch &>/dev/null; then
    substep "Installing fastfetch..."
    local ff_asset="fastfetch-linux-amd64.deb"
    [[ "$deb_arch" == "arm64" ]] && ff_asset="fastfetch-linux-aarch64.deb"
    tmp="$(mktemp -d)"
    curl -fsSL "https://github.com/fastfetch-cli/fastfetch/releases/latest/download/${ff_asset}" \
      -o "$tmp/fastfetch.deb" \
      && sudo apt install -y "$tmp/fastfetch.deb" \
      || substep "fastfetch install failed, skipping"
    rm -rf "$tmp"
  fi

  # awscli v2 has no apt candidate on noble. Installs to /usr/local/aws-cli with
  # symlinks in /usr/local/bin; removal is manual.
  if ! command -v aws &>/dev/null; then
    substep "Installing awscli..."
    local aws_arch="x86_64"
    [[ "$deb_arch" == "arm64" ]] && aws_arch="aarch64"
    tmp="$(mktemp -d)"
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}.zip" -o "$tmp/awscli.zip" \
      && unzip -q "$tmp/awscli.zip" -d "$tmp" \
      && sudo "$tmp/aws/install" --update \
      || substep "awscli install failed, skipping"
    rm -rf "$tmp"
  fi

  # terraform via HashiCorp's apt repo — same keyring pattern as the gh block.
  # Needs gnupg for --dearmor, which is why the apt line above runs first.
  if ! command -v terraform &>/dev/null; then
    substep "Adding HashiCorp apt repo..."
    sudo mkdir -p -m 755 /etc/apt/keyrings
    if curl -fsSL https://apt.releases.hashicorp.com/gpg \
         | sudo gpg --dearmor --yes -o /etc/apt/keyrings/hashicorp.gpg; then
      sudo chmod go+r /etc/apt/keyrings/hashicorp.gpg
      # shellcheck disable=SC1091
      echo "deb [arch=${deb_arch} signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo "$VERSION_CODENAME") main" \
        | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
      sudo apt update && sudo apt install -y terraform || substep "terraform install failed, skipping"
    else
      substep "HashiCorp key fetch failed, skipping terraform"
    fi
  fi

  # act runs GitHub Actions locally, in the Docker this script already installs.
  if ! command -v act &>/dev/null; then
    substep "Installing act..."
    curl -fsSL https://raw.githubusercontent.com/nektos/act/master/install.sh \
      | sudo bash -s -- -b /usr/local/bin \
      || substep "act install failed, skipping"
  fi
}

install_bun() {
  if ! command -v bun &>/dev/null; then
    log "Installing Bun..."
    curl -fsSL https://bun.sh/install | bash
  fi
}

install_fnm_node() {
  # apt has no fnm — use the official installer (drops it in ~/.local/share/fnm).
  if ! command -v fnm &>/dev/null && [[ ! -x "$HOME/.local/share/fnm/fnm" ]]; then
    log "Installing fnm..."
    curl -fsSL https://fnm.vercel.app/install | bash
  fi
  export PATH="$HOME/.local/share/fnm:$PATH"
  command -v fnm &>/dev/null || { substep "fnm not found — skipping Node"; return; }

  log "Installing latest LTS Node.js via fnm..."
  fnm install --lts
  # Set the default BEFORE activating, so `fnm env` picks it up in this shell.
  # `lts-latest` is the alias fnm creates for the newest LTS it installed.
  fnm default lts-latest
  eval "$(fnm env)"
  fnm use default &>/dev/null || true
  substep "Node.js $(node --version 2>/dev/null) (LTS) set as default"
}

# Put an ALREADY-installed fnm/Node on PATH, installing and upgrading nothing.
#
# --agent-setup-only skips install_fnm_node, and on a provisioned box the
# toolchain is activated from .zshrc — so under bash `claude` and `node` do not
# resolve even though they are installed. Without this, agent_setup would decide
# the CLIs are missing and reinstall them, which is the opposite of "only".
activate_existing_node() {
  export PATH="$HOME/.local/share/fnm:$PATH"
  if command -v fnm &>/dev/null; then
    eval "$(fnm env)" || true
    fnm use default &>/dev/null || true
  fi
}

# Echo an npm-global command: direct npm, else via fnm's default node, else empty.
npm_global_cmd() {
  if command -v npm &>/dev/null; then
    echo "npm"
  elif command -v fnm &>/dev/null; then
    echo "fnm exec --using=default npm"
  fi
}

install_pnpm() {
  local npm_cmd; npm_cmd="$(npm_global_cmd)"
  if [[ -n "$npm_cmd" ]]; then
    log "Installing pnpm..."
    $npm_cmd install -g --prefix "$HOME/.local" pnpm
    substep "pnpm installed in ~/.local/bin (shared across fnm Node versions)"
  else
    substep "npm not found — skipping pnpm install"
  fi
}

install_ai_clis() {
  # npm globals — need Node. install_fnm_node activates the default version, but
  # npm_global_cmd falls back to `fnm exec` if PATH activation didn't stick.
  local npm_cmd; npm_cmd="$(npm_global_cmd)"
  if [[ -n "$npm_cmd" ]]; then
    log "Installing AI CLIs (Claude Code, Codex)..."
    # Codex uses bubblewrap (bwrap) for its Linux sandbox.
    sudo apt install -y bubblewrap
    $npm_cmd install -g @anthropic-ai/claude-code @openai/codex
    substep "claude-code + codex installed globally (+ bubblewrap sandbox)"
  else
    substep "npm not found — skipping Claude Code / Codex install"
  fi
}

install_orca_server() {
  bash "$DOTFILES_DIR/scripts/setup-orca-server.sh"
}

install_docker() {
  if ! command -v docker &>/dev/null; then
    log "Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker "$USER"
    substep "Added $USER to the docker group (log out/in to take effect)"
  fi
}

install_claude_swap() {
  log "Installing Claude multi-account switcher..."
  export PATH="$HOME/.local/bin:$PATH"
  command -v pipx &>/dev/null || sudo apt-get install -y --no-install-recommends pipx
  if pipx runpip claude-swap show claude-swap >/dev/null 2>&1; then
    substep "claude-swap already installed; upgrade explicitly with pipx upgrade claude-swap"
  else
    pipx install --python python3 claude-swap
  fi
  command -v cswap >/dev/null
  substep "cswap ready; account sign-ins remain manual"
}

# GitHub-shorthand marketplaces + plugins, shared by both Claude Code and Codex
# (both take `plugin marketplace add owner/repo` and `plugin (install|add)
# name@marketplace`, so the same set installs into each).
#
# Entries are `owner/repo=alias`. The alias is NOT derived from the repo name —
# it comes from the "name" field in that repo's .claude-plugin/marketplace.json,
# and the two differ often enough to matter: expo/skills registers as
# `expo-plugins`. Writing the alias down here is what lets agent_plugin_preflight
# catch an AGENT_PLUGINS entry pointing at a marketplace nothing registers.
AGENT_MARKETPLACES=(
  anthropics/claude-plugins-official=claude-plugins-official
  MrDemonWolf/agent-den=mrdemonwolf
  DietrichGebert/ponytail=ponytail
  mksglu/context-mode=context-mode
  elvismdev/claude-wordpress-skills=claude-wordpress-skills
  # KNOWN BROKEN UPSTREAM (checked 2026-07-29): adding this fails, and so does
  # every expo plugin under it. expo/skills carries a submodule `eval-harness`
  # pointing at github.com/expo/eval-experiments, which is private or gone, and
  # the CLI clones marketplaces with submodules — so the clone aborts and the
  # marketplace never registers. Nothing to fix on our side; kept here so it
  # starts working the moment upstream drops the submodule. The run now says so
  # out loud instead of shrugging.
  expo/skills=expo-plugins
  # Marketplace name is `cloudflare`, from .claude-plugin/marketplace.json.
  # One plugin ships the Workers, Wrangler, Next.js, web-perf, and Turnstile skills.
  cloudflare/skills=cloudflare
)
AGENT_PLUGINS=(
  atlassian@claude-plugins-official
  coderabbit@claude-plugins-official
  frontend-design@claude-plugins-official
  swift-lsp@claude-plugins-official
  mrdw-skills@mrdemonwolf
  ponytail@ponytail
  context-mode@context-mode
  claude-wordpress-skills@claude-wordpress-skills
  # `expo-deployment` and `upgrading-expo` are deprecated upstream aliases that
  # both resolve to ./plugins/expo — installing them got you the same plugin
  # twice under two dead names.
  expo@expo-plugins
  cloudflare@cloudflare
)

# Every failed marketplace/plugin step, replayed at the end of agent_setup.
AGENT_SETUP_FAILURES=()

# Runs one plugin/marketplace command and reports what actually happened.
#
# The old form was `cmd &>/dev/null || substep "... (already installed or
# unavailable)"`, which collapsed "no-op, you already have this" and "this is
# broken and you do not have it" into one reassuring line. That is how the expo
# marketplace failure survived a whole provisioning run on chi-01: the add
# failed, both installs under it failed as a consequence, and the log said
# nothing a person would stop on. Exit status alone can't separate the two
# either — both are non-zero — so match the output.
agent_try() { # <description> <command...>
  local what=$1; shift
  # `rc`, not `status` — that name is a read-only special in zsh, and these
  # helpers get eval'd out of this file by tests and by hand.
  local out rc=0 flat
  out=$("$@" 2>&1) || rc=$?
  if (( rc == 0 )); then
    substep "$what"
  elif grep -qiE 'already (installed|added|exists|present)|is already' <<<"$out"; then
    substep "$what (already present)"
  else
    # These tools spew a whole git clone transcript, and the reason lands at the
    # END of it — a naive head-of-output would show a progress bar and a temp
    # path, which hides the error about as well as /dev/null did. Drop the
    # progress noise, prefer the specific git error over its generic trailer,
    # keep the last few lines, flatten, cap.
    flat=$(printf '%s\n' "$out" \
      | grep -avE 'Updating files|Receiving objects|Resolving deltas|Cloning into|remote: (Counting|Compressing|Enumerating|Total)') \
      || flat=$out
    if grep -qiE 'fatal:|not found' <<<"$flat"; then
      flat=$(grep -iE 'fatal:|not found' <<<"$flat")
    fi
    flat=$(tail -n 3 <<<"$flat" | tr '\n' ' ' | tr -s ' ')
    substep "FAILED  $what"
    substep "        ${flat:0:240}"
    AGENT_SETUP_FAILURES+=("$what")
    return 1
  fi
}

# Drops a recorded failure that a later fallback went on to fix. Without this the
# closing summary would report a step that actually succeeded, which is the same
# class of lie as reporting success for a step that failed.
agent_forget_failure() { # <description>
  local keep=() f
  for f in "${AGENT_SETUP_FAILURES[@]}"; do
    [[ "$f" == "$1" ]] || keep+=("$f")
  done
  AGENT_SETUP_FAILURES=(${keep[@]+"${keep[@]}"})
}

# Where submodule-free marketplace clones live. Not ~/.claude — that directory
# is the CLI's, and a hand-managed checkout inside it invites a future `plugin
# marketplace remove` to take the clone with it.
MARKETPLACE_CACHE="$HOME/.local/share/claude-marketplaces"

# Last resort for a marketplace the CLI cannot clone the way it wants to.
#
# expo/skills carries a submodule pointing at expo/eval-experiments, which is
# private (added in expo/skills#105 for Expo's own eval CI — no value to anyone
# installing the plugin). Claude Code clones marketplaces with
# --recurse-submodules, so the clone aborts and nothing registers; codex does not
# recurse, which is exactly why codex installs the same repo without complaint.
#
# Cloning without submodules and adding the resulting DIRECTORY works, under the
# same alias with the same plugins. This runs ONLY after the normal add has
# already failed, so the day upstream drops the submodule the ordinary path
# succeeds first and this never fires. Nothing to remember to undo.
marketplace_add_local() { # <owner/repo> <cli>
  local repo=$1 cli=$2
  local dir="$MARKETPLACE_CACHE/${repo//\//-}"
  mkdir -p "$MARKETPLACE_CACHE"
  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" pull --ff-only -q 2>/dev/null \
      || substep "        (couldn't refresh $dir — using the existing checkout)"
  elif ! git clone -q --depth 1 --no-recurse-submodules \
         "https://github.com/$repo.git" "$dir" 2>/dev/null; then
    return 1
  fi
  if agent_try "$cli marketplace $repo (via submodule-free local clone)" \
       "$cli" plugin marketplace add "$dir"; then
    agent_forget_failure "$cli marketplace $repo"
  fi
}

# Catches an AGENT_PLUGINS entry whose @marketplace nothing in
# AGENT_MARKETPLACES registers. That mismatch is unfixable at install time and
# silent at runtime, so check it before touching the box.
agent_plugin_preflight() {
  local known=" " m p rc=0
  for m in "${AGENT_MARKETPLACES[@]}"; do known+="${m##*=} "; done
  for p in "${AGENT_PLUGINS[@]}"; do
    if [[ "$known" != *" ${p##*@} "* ]]; then
      substep "BUG: $p names marketplace '${p##*@}', which AGENT_MARKETPLACES never registers"
      rc=1
    fi
  done
  return $rc
}

install_playwright() {
  log "Installing Playwright browsers and Linux dependencies..."
  sudo apt-get install -y --no-install-recommends xvfb xauth
  # Seed the cache; each project must also install browsers with its own locked CLI.
  npx --yes playwright@1.64.1 install --with-deps chromium webkit
  substep "For each project: install its dependencies, then run its local Playwright install --with-deps"
}

install_php() {
  log "Installing PHP CLI and Composer..."
  sudo apt-get install -y --no-install-recommends \
    php-cli php-curl php-mbstring php-xml php-zip composer
}

install_chrome() {
  # Google publishes native amd64 and arm64 packages; other arches use Chromium.
  if command -v google-chrome-stable &>/dev/null; then
    substep "Google Chrome already installed"
    return
  fi
  local arch; arch="$(dpkg --print-architecture)"
  if [[ "$arch" == "amd64" || "$arch" == "arm64" ]]; then
    log "Installing Google Chrome ($arch)..."
    sudo apt-get install -y --no-install-recommends gnupg
    sudo mkdir -p -m 755 /etc/apt/keyrings
    curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
      | sudo gpg --batch --yes --dearmor -o /etc/apt/keyrings/google-chrome.gpg
    echo "deb [arch=$arch signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
      | sudo tee /etc/apt/sources.list.d/google-chrome.list >/dev/null
    sudo apt update
    sudo apt-get install -y --no-install-recommends google-chrome-stable fonts-liberation
    substep "google-chrome-stable installed ($(google-chrome-stable --version 2>/dev/null))"
  else
    if command -v chromium &>/dev/null || command -v chromium-browser &>/dev/null; then
      substep "Chromium already installed"
      return
    fi
    log "Installing Chromium ($arch)..."
    sudo apt install -y chromium fonts-liberation 2>/dev/null \
      || sudo apt install -y chromium-browser fonts-liberation
    substep "chromium installed"
    # On 24.04 `chromium` is a snap shim, and the chromium snap pulls the cups
    # snap for printing — which then listens on 0.0.0.0:631. A print server on a
    # headless box is pure attack surface. UFW blocks it from outside, but there
    # is no reason to run it at all. Observed on chi-01.
    if snap list cups &>/dev/null; then
      sudo snap stop --disable cups &>/dev/null \
        && substep "cups snap disabled (was listening on :631)"
    fi
  fi
}

# Ubuntu cloud images ship minimized: no man pages, stripped docs. `man ls`
# returns nothing, which is miserable on a box you actually work on.
#
# The side effect must not be silent. unminimize installs the ubuntu-server
# metapackage, which drags in nfs-common, which drags in rpcbind — and rpcbind
# listens on 0.0.0.0:111. UFW blocks it from the internet, but a portmapper on a
# dev box is pointless attack surface, so it gets turned off in the same breath.
# Observed on chi-01: a run that "just restored man pages" opened a port.
#
# Runs last because it is slow and reinstalls a lot of packages; nothing above
# should wait on it, and its failure must not cost you the toolchain.
restore_docs() {
  command -v unminimize &>/dev/null || { substep "unminimize is unavailable"; return 1; }
  # Oracle kernel metapackages must advance together before unminimize's fix-policy pass.
  if dpkg-query -W -f='${db:Status-Status}' linux-oracle 2>/dev/null | grep -x installed >/dev/null; then
    sudo apt-get install -y linux-oracle || return 1
  fi
  log "Restoring docs and man pages (unminimize)..."
  local result=0
  # yes exits with SIGPIPE when unminimize finishes; only the consumer determines success.
  (set +o pipefail; yes | sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a unminimize) || result=$?

  if systemctl list-unit-files rpcbind.socket --no-legend 2>/dev/null | grep '^rpcbind' >/dev/null; then
    sudo systemctl disable --now rpcbind.socket rpcbind.service || return 1
    substep "rpcbind disabled (not needed on this devbox)"
  fi
  if [[ "$result" -ne 0 ]]; then
    substep "unminimize failed; fix the reported package errors before retrying"
    return "$result"
  fi
  substep "unminimize completed"
}

install_portable_mcps() {
  local entry name url
  for entry in \
    'atlassian=https://mcp.atlassian.com/v1/mcp' \
    'openaiDeveloperDocs=https://developers.openai.com/mcp' \
    'mobbin=https://api.mobbin.com/mcp' \
    'dub-links=https://mcp.dub.sh/mcp/dub-links'; do
    name="${entry%%=*}"; url="${entry#*=}"
    if command -v claude &>/dev/null; then
      agent_try "Claude $name MCP" claude mcp add --scope user --transport http "$name" "$url" || true
    fi
  done
  # `codex mcp add --url` starts OAuth immediately; provision definitions only.
  python3 - "$HOME/.codex/config.toml" "$DOTFILES_DIR/config/agent/codex/config.toml" <<'PY'
from pathlib import Path
import os, re, stat, sys, tempfile, tomllib
path, source = map(Path, sys.argv[1:])
if path.is_symlink():
    raise SystemExit('Refusing to replace a symbolic-link Codex config')
original = path.read_text()
text = original
existing = tomllib.loads(text).get('mcp_servers', {})
template = source.read_text()
for name in tomllib.loads(template).get('mcp_servers', {}):
    if name in existing:
        continue
    header = re.escape(f'[mcp_servers.{name}]')
    block = re.search(r'^' + header + r'\n.*?(?=^\[|\Z)', template, re.M | re.S)
    if not block:
        raise SystemExit(f'Missing MCP template section: {name}')
    text += '\n' + block[0].rstrip() + '\n'
    print(f'Codex {name} MCP definition added; authenticate separately')
tomllib.loads(text)
if text != original:
    if path.read_text() != original:
        raise SystemExit('Codex config changed during setup; retry without overwriting it')
    with tempfile.NamedTemporaryFile(mode='w', dir=path.parent, delete=False) as handle:
        handle.write(text)
    os.chmod(handle.name, stat.S_IMODE(path.stat().st_mode))
    os.replace(handle.name, path)
PY
}

# Skill copies this repo used to ship and has since removed. `cp -R` only adds
# files, so a box provisioned earlier keeps them, and a later sync.sh run from
# that box would copy them back into the repo. Remove exactly these paths.
RETIRED_AGENT_SKILL_PATHS=(
  .claude/skills/swiftui-pro/skills .claude/skills/swiftui-pro/.claude-plugin
  .claude/skills/swift-testing-pro/skills .claude/skills/swift-testing-pro/.claude-plugin
  .claude/skills/swift-concurrency-pro/skills .claude/skills/swift-concurrency-pro/.claude-plugin
  .codex/skills/swiftui-pro/skills .codex/skills/swiftui-pro/.claude-plugin
  .codex/skills/swift-testing-pro/skills .codex/skills/swift-testing-pro/.claude-plugin
  .codex/skills/swift-concurrency-pro/skills .codex/skills/swift-concurrency-pro/.claude-plugin
  .claude/skills/wordpress-expert/skills .claude/skills/wordpress-expert/.claude-plugin
  .claude/skills/wordpress-expert/.codex-plugin .claude/skills/wordpress-expert/commands
  .claude/skills/wordpress-expert/README.md
  .codex/skills/wordpress-expert/skills .codex/skills/wordpress-expert/.claude-plugin
  .codex/skills/wordpress-expert/.codex-plugin .codex/skills/wordpress-expert/commands
  .codex/skills/wordpress-expert/README.md
  .claude/skills/wordpress-expert-skill .codex/skills/wordpress-expert-skill
  .agents/skills/wordpress-expert-skill
)

# Copy a skill pack one skill at a time. Some installers (Orca, npx skills)
# keep the real copy in ~/.agents/skills and link it into ~/.claude/skills or
# ~/.codex/skills. `cp -R` cannot replace those links and, under set -e, would
# stop the whole setup, so a linked skill is left to the tool that manages it.
copy_skill_pack() { # <source dir> <destination dir>
  local src=$1 dest=$2 skill name copied=0 linked=()
  mkdir -p "$dest"
  for skill in "$src"/*; do
    [ -e "$skill" ] || continue
    name=${skill##*/}
    if [ -L "$dest/$name" ]; then
      linked+=("$name")
      continue
    fi
    cp -R "$skill" "$dest/"
    copied=$((copied + 1))
  done
  substep "$copied skills installed"
  [ "${#linked[@]}" -eq 0 ] || substep "left ${#linked[@]} linked skill(s) to their installer: ${linked[*]}"
}

remove_retired_agent_skills() {
  local path removed=0
  for path in "${RETIRED_AGENT_SKILL_PATHS[@]}"; do
    if [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ]; then
      rm -rf -- "${HOME:?}/$path"
      removed=$((removed + 1))
    fi
  done
  [ "$removed" -eq 0 ] || substep "removed $removed retired skill path(s)"
}

install_shared_skill_index() {
  local agent_dir=$1
  # Codex discovers shared skills through a flat ~/.agents/skills index. Store
  # portable Claude-relative paths in git and recreate machine-local links.
  log "Installing shared skill index..."
  mkdir -p "$HOME/.agents/skills"
  local skill_name skill_path skill_link indexed=0
  while IFS=$'\t' read -r skill_name skill_path; do
    [ -n "$skill_name" ] || continue
    skill_link="$HOME/.agents/skills/$skill_name"
    if [ ! -d "$HOME/.claude/skills/$skill_path" ]; then
      substep "Missing shared skill target: $skill_path"
      continue
    fi
    if [ -e "$skill_link" ] || [ -L "$skill_link" ]; then
      substep "$skill_link exists, leaving it alone"
      continue
    fi
    ln -s "$HOME/.claude/skills/$skill_path" "$skill_link"
    indexed=$((indexed + 1))
  done < "$agent_dir/shared-skills.tsv"
  substep "$indexed new shared skills indexed"
}

agent_setup() {
  # Needs the Claude Code CLI — install the AI CLIs if they're not here yet.
  command -v claude &>/dev/null || install_ai_clis
  local agent_dir="$DOTFILES_DIR/config/agent"

  python3 "$DOTFILES_DIR/scripts/apply-agent-instructions.py"

  mkdir -p "$HOME/.claude/skills"
  if [[ -f "$HOME/.claude/settings.json" && ! -e "$HOME/.claude/settings.json.backup" ]]; then
    cp -p "$HOME/.claude/settings.json" "$HOME/.claude/settings.json.backup"
  fi

  # Preserve any existing Claude status command before applying the curated
  # settings below. The local apply helper keeps that command in a user-only
  # sidecar and chains its output after the shared status line.
  python3 "$DOTFILES_DIR/scripts/apply-agent-statusline.py" --claude-only

  # Curated portable Claude Code settings (model, permissions, plugins, and
  # shared statusline). Written first so plugins load declaratively.
  log "Installing Claude Code settings + skills..."
  remove_retired_agent_skills
  cp "$agent_dir/claude/settings.json" "$HOME/.claude/settings.json"
  copy_skill_pack "$agent_dir/claude/skills" "$HOME/.claude/skills"
  substep "settings.json installed"

  local m p
  agent_plugin_preflight || substep "^ fix the arrays in server-dev.sh; installing the rest anyway"

  # Claude Code plugins — add each marketplace, then install each plugin.
  if command -v claude &>/dev/null; then
    log "Adding Claude Code plugin marketplaces..."
    for m in "${AGENT_MARKETPLACES[@]}"; do
      # agent_try returns non-zero on a real failure, so the fallback only runs
      # when the normal add genuinely didn't work. `|| true` keeps set -e out of
      # it when both paths fail — that is reported, not fatal.
      agent_try "claude marketplace ${m%%=*}" claude plugin marketplace add "${m%%=*}" \
        || marketplace_add_local "${m%%=*}" claude || true
    done
    log "Installing Claude Code plugins..."
    for p in "${AGENT_PLUGINS[@]}"; do
      agent_try "claude plugin $p" claude plugin install "$p" || true
    done
  else
    substep "claude CLI missing — skipped plugins + Jira MCP"
  fi

  # Codex: Linux-safe config.toml (drops macOS-only servers).
  #
  # Write it ONLY when it does not already exist. `codex plugin marketplace add`
  # records its marketplaces *inside* this same file, so copying the pristine
  # repo copy over the top silently deletes every registration the previous run
  # made. The failure is nasty because it is not visible here: the marketplace
  # snapshots under ~/.codex/plugins/cache survive, so the next `marketplace add`
  # refuses with "already added from a different source" while
  # `marketplace list` reports "No plugin marketplaces in scope" — and every
  # single `codex plugin add` then fails with "not found in marketplace".
  #
  # Observed on chi-01: config.toml byte-identical to the repo copy, cache full
  # of marketplaces, 10 of 11 agent-setup failures traced to exactly this.
  #
  # Cost of this fix: repo edits to config.toml no longer reach a box that
  # already has one. That is the right trade — the file is model/effort/MCP
  # settings that rarely change, against silently breaking every codex plugin.
  log "Installing Codex config..."
  mkdir -p "$HOME/.codex"
  if [[ -f "$HOME/.codex/config.toml" ]]; then
    substep "$HOME/.codex/config.toml exists, leaving it alone (it holds your marketplaces)"
    substep "missing portable MCP entries are merged below; existing values are kept"
  else
    cp "$agent_dir/codex/config.toml" "$HOME/.codex/config.toml"
  fi

  python3 "$DOTFILES_DIR/scripts/apply-agent-statusline.py"
  substep "shared Claude status line + Codex usage footer configured"
  install_portable_mcps

  log "Installing Codex skills..."
  mkdir -p "$HOME/.codex/skills"
  copy_skill_pack "$agent_dir/codex/skills" "$HOME/.codex/skills"

  install_shared_skill_index "$agent_dir"

  # Codex plugins — same Git marketplaces + plugin set as Claude (Codex takes
  # `plugin marketplace add owner/repo` and `plugin add name@marketplace`).
  if command -v codex &>/dev/null; then
    log "Adding Codex plugin marketplaces (same as Claude)..."
    for m in "${AGENT_MARKETPLACES[@]}"; do
      # Two unrelated failures stack up here, so both get a turn.
      #
      # First: boxes provisioned before the config.toml clobber was fixed had
      # their registrations wiped while ~/.codex/plugins/cache survived, so
      # `add` refuses with "already added from a different source" while
      # `marketplace list` shows nothing. `remove` clears the stale entry and
      # lets the add land.
      #
      # Second: a repo the CLI cannot clone at all (see expo/skills) needs the
      # submodule-free local clone. codex doesn't recurse submodules so it has
      # never needed that one — it gets it anyway rather than encoding "expo is
      # Claude's problem only", which stops being true the moment another repo
      # does the same thing.
      #
      # Both are no-ops on a healthy box.
      if ! codex plugin marketplace add "${m%%=*}" &>/dev/null; then
        codex plugin marketplace remove "${m##*=}" &>/dev/null || true
        agent_try "codex marketplace ${m%%=*}" codex plugin marketplace add "${m%%=*}" \
          || marketplace_add_local "${m%%=*}" codex || true
      fi
    done
    log "Installing Codex plugins..."
    for p in "${AGENT_PLUGINS[@]}"; do
      agent_try "codex plugin $p" codex plugin add "$p" || true
    done
  else
    substep "codex CLI missing — skipped codex plugins"
  fi

  substep "Agent setup done. Jira/Atlassian needs a one-time OAuth login —"
  substep "  see $DOTFILES_DIR/docs/jira-mcp-setup.md (claude: /mcp; codex: first run)."

  if (( ${#AGENT_SETUP_FAILURES[@]} > 0 )); then
    echo ""
    echo "==> ${#AGENT_SETUP_FAILURES[@]} agent-setup step(s) FAILED — the rest of the box is fine:"
    printf '      - %s\n' "${AGENT_SETUP_FAILURES[@]}"
    echo "    None of this needs you to be logged in — these are git clones, not"
    echo "    API calls. To retry just this step, without rebuilding the box:"
    echo "      bash <(curl -fsSL $RAW_URL) --agent-setup-only"
    echo "    Or re-run one by hand to see its full error, e.g."
    echo "      claude plugin marketplace add <owner/repo>"
  fi
}

# ── Run ──────────────────────────────────────────────────────────────────────

detect_os
if [[ "$OS" == "Darwin" ]]; then
  echo "==> server-dev.sh is Linux-only. On macOS use ./install.sh (Brewfile + OrbStack)."
  exit 1
fi

# --agent-setup-only: the agent step and nothing else. No apt, no Docker, no
# chsh, no dotfile copies. Meant for a box this script already provisioned —
# typically to retry plugin installs that failed the first time.
if [[ -n "$AGENT_SETUP_ONLY" ]]; then
  activate_existing_node
  # On a box that was never provisioned there is no Node, so the agent CLIs
  # cannot be installed and agent_setup would do half its job quietly: copy
  # settings and skills, then skip every plugin. Refuse instead. A box that
  # looks configured and isn't is the exact failure this whole change exists to
  # stop.
  if ! command -v claude &>/dev/null && [[ -z "$(npm_global_cmd)" ]]; then
    echo "==> --agent-setup-only is for a box this script already provisioned." >&2
    echo "    No Node toolchain found here, so the agent CLIs can't be installed" >&2
    echo "    and every plugin step would be skipped. Run the full setup first:" >&2
    echo "      bash <(curl -fsSL $RAW_URL) --agent-setup" >&2
    exit 1
  fi
  agent_setup
  echo ""
  echo "==> Agent setup done. Nothing else was touched (--agent-setup-only)."
  exit 0
fi

# Home directory layout
create_home_dirs

# Before anything fetches: a dead IPv6 default route makes bun install hang
# forever and slows apt/curl down.
prefer_ipv4_if_v6_is_dead

# Base environment (shared with server.sh)
install_base_packages
install_oh_my_zsh
install_zsh_plugins
install_oh_my_posh
copy_configs "$DOTFILES_DIR/config/server"

# Dev tooling
install_dev_packages
bash "$DOTFILES_DIR/scripts/setup-rust.sh"
if [[ -n "$INSTALL_EXTRAS" ]]; then install_extra_clis; fi
install_bun
install_fnm_node
[[ -n "$INSTALL_PNPM" ]] && install_pnpm
[[ -n "$INSTALL_AI" ]] && install_ai_clis
[[ -n "$AGENT_SETUP" ]] && agent_setup
[[ -n "$INSTALL_AI$AGENT_SETUP" ]] && install_claude_swap
if [[ -n "$INSTALL_PLAYWRIGHT" ]]; then install_playwright; fi
if [[ -n "$INSTALL_PHP" ]]; then install_php; fi
[[ -n "$INSTALL_CHROME" ]] && install_chrome
install_docker
[[ -n "$INSTALL_ORCA" ]] && install_orca_server

# Slow and package-heavy; only requested full documentation restores run.
if [[ -n "$INSTALL_DOCS" ]]; then restore_docs; fi

# Cloud images create the default user with a locked password, and chsh
# authenticates through PAM against it — so this can fail on a perfectly good
# box. Under `set -e` that used to kill the script here, taking the Next-steps
# block with it, including the one line that tells you to verify key login
# before disconnecting. The least important step was destroying the most
# important safety net.
set_default_shell || substep "chsh failed — run: sudo chsh -s \$(which zsh) $(id -un)"

echo ""
echo "==> Done! Next steps:"
echo "    - Open a SECOND SSH session NOW to confirm key login still works"
echo "      before you disconnect this one (sshd was just reloaded)."
echo "    - Reconnect your SSH session to start using zsh + fnm."
echo "    - Log out and back in for Docker group membership to apply."
echo "    - Run 'gh auth login' to authenticate the GitHub CLI."
echo "      To scope gh to a single org, use a fine-grained PAT:"
echo "      gh auth login --with-token < token.txt   (see README)"
if [[ -n "$AGENT_SETUP" ]]; then
echo "    - Run 'claude' once to log in to your Claude Code account. Plugins are"
echo "      already installed — they are git clones and need no login — so this"
echo "      is only about signing in. To redo the plugin step later (say, after"
echo "      a marketplace that was down comes back), re-run just that step:"
echo "      bash <(curl -fsSL $RAW_URL) --agent-setup-only"
echo "    - Multi-account Claude: save each login with 'cswap add', then use"
echo "      'cswap list' and 'cswap switch 2'. See README for safe onboarding."
fi
echo "    - Reach dev app ports from your laptop with SSH forwarding, e.g.:"
echo "      ssh -L 3000:localhost:3000 $USER@<this-box>   (see README)"
