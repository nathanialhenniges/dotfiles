#!/bin/bash
# Managed by dotfiles orca-tunnels.sh
# Controls SSH forwards to remote Orca servers and this Mac's existing Cloudflare connector.
set -euo pipefail

# name  local-port  ssh-alias  mode (auto = start at login and keep alive)
TUNNELS=(
  'cloud 16768 mrdemonwolf-dev manual'
  'mini 16769 mdws-mini-dev manual'
)
# This separately provisioned agent connects the phone to Orca on the MacBook Pro.
CF_LABEL=com.mrdemonwolf.cloudflared.mbp-orca
CF_PLIST="$HOME/Library/LaunchAgents/$CF_LABEL.plist"
# Credentials stay on this Mac; only their path belongs in the public repo.
CF_TOKEN="$HOME/.config/cloudflared/macbook-orca.token"
REMOTE=127.0.0.1:6769
PREFIX=com.nathanialhenniges.orca-tunnel
MARKER='# Managed by dotfiles orca-tunnels.sh'

die() { echo "error: $*" >&2; exit 1; }
usage() {
  cat <<'EOF'
Usage: orca-tunnels <command> [cloud|mini|all|orca-mbp]

  install [--dry-run]   Write LaunchAgents and the orca-tunnels command
  uninstall             Remove managed SSH forwards and this command
  status                Show each tunnel (default command)
  start | stop | restart [name]
  start | stop | restart orca-mbp   Manage this Mac's Cloudflare Orca connector

cloud and mini start only when asked and do not restart automatically.
Bulk start/stop/restart (all) controls SSH forwards; choose orca-mbp explicitly.
EOF
}

[[ $(uname -s) == Darwin ]] || die 'orca-tunnels runs on macOS only'
[[ ${HOME:-} == /* && -d "${HOME:-}" ]] || die 'HOME must be an existing absolute directory'
AGENTS="$HOME/Library/LaunchAgents"
LOGS="$HOME/Library/Logs/orca-tunnels"
BIN="$HOME/.local/bin/orca-tunnels"
DOMAIN="gui/$(id -u)"

# Prints "name port alias mode" for one tunnel or all of them.
select_tunnels() {
  local want=${1:-all} found=false row name
  for row in "${TUNNELS[@]}"; do
    read -r name _ <<<"$row"
    if [[ "$want" == all || "$want" == "$name" ]]; then echo "$row"; found=true; fi
  done
  [[ "$found" == true ]] || die "unknown tunnel: $want (use cloud, mini or all)"
}

# Reuse the existing agent so restarting preserves its tunnel identity and credentials.
cloudflare_agent() {
  local action=$1
  [[ -f "$CF_PLIST" && ! -L "$CF_PLIST" ]] || die "Cloudflare Orca LaunchAgent missing: $CF_PLIST"
  case "$action" in
    start|restart)
      [[ -f "$CF_TOKEN" && ! -L "$CF_TOKEN" ]] || die "Cloudflare tunnel token missing: $CF_TOKEN"
      launchctl print "$DOMAIN/$CF_LABEL" >/dev/null 2>&1 || launchctl bootstrap "$DOMAIN" "$CF_PLIST"
      if [[ "$action" == restart ]]; then launchctl kickstart -k "$DOMAIN/$CF_LABEL"; else launchctl kickstart "$DOMAIN/$CF_LABEL"; fi ;;
    stop)
      if launchctl print "$DOMAIN/$CF_LABEL" >/dev/null 2>&1; then
        launchctl bootout "$DOMAIN/$CF_LABEL"
      fi ;;
  esac
}

plist() {
  local name=$1 port=$2 alias=$3 mode=$4 keep=false
  [[ "$alias" =~ ^[A-Za-z0-9._-]+$ ]] || die "unsafe SSH alias: $alias"
  [[ "$mode" == auto ]] && keep=true
  cat <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$PREFIX.$name</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/ssh</string>
    <string>-N</string>
    <string>-o</string><string>ExitOnForwardFailure=yes</string>
    <string>-o</string><string>BatchMode=yes</string>
    <string>-o</string><string>ServerAliveInterval=15</string>
    <string>-o</string><string>ServerAliveCountMax=3</string>
    <string>-L</string><string>127.0.0.1:$port:$REMOTE</string>
    <string>$alias</string>
  </array>
  <key>RunAtLoad</key><$keep/>
  <key>KeepAlive</key><$keep/>
  <key>ThrottleInterval</key><integer>30</integer>
  <key>ProcessType</key><string>Background</string>
  <key>StandardOutPath</key><string>$LOGS/$name.log</string>
  <key>StandardErrorPath</key><string>$LOGS/$name.log</string>
</dict>
</plist>
EOF
}

loaded() { launchctl print "$DOMAIN/$PREFIX.$1" >/dev/null 2>&1; }
listening() { lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1; }

cmd_install() {
  local dry=${1:-} row name port alias mode file
  if [[ "$dry" == --dry-run ]]; then
    while read -r name port alias mode; do
      echo "Would write $AGENTS/$PREFIX.$name.plist: 127.0.0.1:$port -> $alias $REMOTE ($mode)"
    done < <(select_tunnels all)
    echo "Would install $BIN. No SSH config, firewall or server changes."
    return
  fi
  for path in "$AGENTS" "$LOGS" "$HOME/.local/bin"; do
    [[ ! -L "$path" ]] || die "refusing symbolic-link directory: $path"
  done
  mkdir -p "$AGENTS" "$LOGS" "$HOME/.local/bin"
  chmod 700 "$LOGS"
  if [[ -e "$BIN" || -L "$BIN" ]]; then
    [[ ! -L "$BIN" ]] && grep -qxF "$MARKER" "$BIN" || die "refusing to replace unmanaged $BIN"
  fi
  install -m 755 "${BASH_SOURCE[0]}" "$BIN"
  while read -r name port alias mode; do
    file="$AGENTS/$PREFIX.$name.plist"
    [[ ! -L "$file" ]] || die "refusing symbolic-link LaunchAgent: $file"
    plist "$name" "$port" "$alias" "$mode" > "$file.tmp"
    plutil -lint -s "$file.tmp" || die "invalid plist for $name"
    mv "$file.tmp" "$file"
    loaded "$name" && launchctl bootout "$DOMAIN/$PREFIX.$name" 2>/dev/null || true
    launchctl bootstrap "$DOMAIN" "$file"
    echo "Installed $name ($mode): localhost:$port -> $alias"
  done < <(select_tunnels all)
}

cmd_uninstall() {
  local name
  while read -r name _; do
    loaded "$name" && launchctl bootout "$DOMAIN/$PREFIX.$name" 2>/dev/null || true
    rm -f "$AGENTS/$PREFIX.$name.plist"
  done < <(select_tunnels all)
  if [[ -f "$BIN" && ! -L "$BIN" ]] && grep -qxF "$MARKER" "$BIN"; then rm -f "$BIN"; fi
  echo 'Removed Orca tunnels.'
}

cmd_status() {
  local name port alias mode state
  printf '%-6s %-6s %-16s %-7s %s\n' TUNNEL PORT ALIAS MODE STATE
  while read -r name port alias mode; do
    if listening "$port"; then state=up
    elif ! [[ -f "$AGENTS/$PREFIX.$name.plist" ]]; then state='not installed'
    elif loaded "$name" && [[ "$mode" == auto ]]; then state="down, retrying (log: $LOGS/$name.log)"
    else state="down (orca-tunnels start $name)"
    fi
    printf '%-6s %-6s %-16s %-7s %s\n' "$name" "$port" "$alias" "$mode" "$state"
  done < <(if [[ "${1:-all}" == orca-mbp ]]; then :; else select_tunnels "${1:-all}"; fi)
  if [[ "${1:-all}" == all || "${1:-}" == orca-mbp ]]; then
    if [[ -f "$CF_PLIST" ]]; then
      # Loaded means launchd knows the agent; it does not prove a Cloudflare connection.
      if launchctl print "$DOMAIN/$CF_LABEL" >/dev/null 2>&1; then state=loaded; else state=down; fi
      printf '%-6s %-6s %-16s %-7s %s\n' orca-mbp cloudflared "LaunchAgent" "$state" "$CF_LABEL"
    else printf '%-6s %-6s %-16s %-7s %s\n' orca-mbp cloudflared "LaunchAgent" absent "$CF_PLIST"; fi
  fi
}

cmd_start() {
  local name
  while read -r name _; do
    [[ -f "$AGENTS/$PREFIX.$name.plist" ]] || die "not installed; run: orca-tunnels install"
    loaded "$name" || launchctl bootstrap "$DOMAIN" "$AGENTS/$PREFIX.$name.plist"
    launchctl kickstart "$DOMAIN/$PREFIX.$name"
  done < <(select_tunnels "${1:-all}")
}

# Unloads until the next start.
cmd_stop() {
  local name
  while read -r name _; do
    loaded "$name" && launchctl bootout "$DOMAIN/$PREFIX.$name" 2>/dev/null || true
  done < <(select_tunnels "${1:-all}")
}

cmd_restart() {
  local name
  while read -r name _; do
    [[ -f "$AGENTS/$PREFIX.$name.plist" ]] || die "not installed; run: orca-tunnels install"
    loaded "$name" || launchctl bootstrap "$DOMAIN" "$AGENTS/$PREFIX.$name.plist"
    launchctl kickstart -k "$DOMAIN/$PREFIX.$name"
  done < <(select_tunnels "${1:-all}")
}

command=${1:-status}
[[ $# -le 2 ]] || die 'too many arguments'
# Validate here: a die inside the process substitutions below cannot stop the script.
if [[ "$command" =~ ^(status|start|stop|restart)$ ]]; then
  if [[ "${2:-all}" != orca-mbp ]]; then select_tunnels "${2:-all}" >/dev/null; fi
fi
case "$command" in
  install) cmd_install "${2:-}" ;;
  uninstall) cmd_uninstall ;;
  status) cmd_status "${2:-all}" ;;
  start|stop|restart)
    if [[ "${2:-}" == orca-mbp ]]; then cloudflare_agent "$command"; echo "Cloudflare Orca connector $command requested (token kept private)."
    else case "$command" in start) cmd_start "${2:-all}" ;; stop) cmd_stop "${2:-all}" ;; restart) cmd_restart "${2:-all}" ;; esac; fi ;;
  -h|--help|help) usage ;;
  *) usage >&2; exit 1 ;;
esac
