#!/bin/bash
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/config/.scripts/obs-scenes-backup"
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT

home="$fixture/home"
drive="$fixture/GoogleDrive-test"
obs="$home/Library/Application Support/obs-studio"
mkdir -p "$obs/basic/scenes" "$obs/basic/profiles/Streaming" "$obs/plugin_config/obs-browser/Cache" \
  "$obs/logs" "$obs/plugins/Example.plugin" "$drive/My Drive/Backups"
printf '{"scene":1}\n' > "$obs/basic/scenes/Streaming.json"
printf 'cache\n' > "$obs/plugin_config/obs-browser/Cache/junk"
printf 'log\n' > "$obs/logs/old.txt"
host=$(scutil --get LocalHostName 2>/dev/null || hostname -s)
dest="$drive/My Drive/Backups/OBS/$host"

run() { env HOME="$home" MEDIA_BACKUP_DRIVE="$drive" "$script" "$@"; }

# Dry run writes nothing.
run --dry-run >/dev/null
test ! -e "$dest"

# Missing Drive fails and creates nothing.
if env HOME="$home" MEDIA_BACKUP_DRIVE="$fixture/nope" "$script" >/dev/null 2>&1; then
  echo 'Missing Drive was accepted.' >&2; exit 1
fi
test ! -e "$fixture/nope"

# A real run makes a verified zip with scenes, no cache or logs, plus the plugin list.
run >/dev/null
zip_file=$(find "$dest" -name 'OBS-*.zip' | head -1)
test -n "$zip_file"
listing=$(unzip -Z1 "$zip_file")
case "$listing" in *basic/scenes/Streaming.json*) ;; *) echo 'Scenes missing from backup.' >&2; exit 1 ;; esac
case "$listing" in *plugins.txt*) ;; *) echo 'Plugin list missing from backup.' >&2; exit 1 ;; esac
case "$listing" in *obs-browser*|*logs/*) echo 'Cache or logs leaked into the backup.' >&2; exit 1 ;; esac
test "$(stat -f '%Lp' "$zip_file" 2>/dev/null || stat -c '%a' "$zip_file")" = 600

# Pruning keeps the newest N and leaves unrelated files alone.
for d in 01 02 03 04; do : > "$dest/OBS-$host-2025-01-$d-000000.zip"; done
printf 'mine\n' > "$dest/notes.txt"
sleep 1 # backups are named to the second
run --keep 2 >/dev/null
test "$(find "$dest" -name 'OBS-*.zip' | wc -l | tr -d ' ')" = 2
test -f "$dest/notes.txt"

# Bad input is rejected.
if run --keep 0 >/dev/null 2>&1; then echo '--keep 0 was accepted.' >&2; exit 1; fi

echo 'obs-scenes-backup: backup, exclusions, pruning and safety checks passed'
