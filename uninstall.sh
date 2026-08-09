#!/bin/sh
set -eu

KASM_HOME="${KASM_HOME:-/home/kasm-user}"
DESKTOP_FILE="${DESKTOP_FILE:-$KASM_HOME/Desktop/firefox-esr.desktop}"
TESTING="${KASM_FIX_TESTING:-0}"
WRAPPER="$KASM_HOME/.local/bin/firefox-kasm"
PROFILE_DIR="$KASM_HOME/.mozilla/firefox/root-kasm"
BACKUP_FILE="$KASM_HOME/.local/share/kasm-backups/firefox-esr.desktop.bak-before-kasm-fix"
REMOVE_PROFILE=0

[ "${1:-}" = "--remove-profile" ] && REMOVE_PROFILE=1

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[ "$TESTING" = "1" ] || [ "$(id -u)" -eq 0 ] || fail "Run as root."
[ -f "$BACKUP_FILE" ] || fail "Backup not found: $BACKUP_FILE"
[ -f "$DESKTOP_FILE" ] || fail "Desktop launcher not found: $DESKTOP_FILE"

cat "$BACKUP_FILE" > "$DESKTOP_FILE"
chmod +x "$DESKTOP_FILE"
rm -f "$WRAPPER"

if [ "$REMOVE_PROFILE" -eq 1 ]; then
  rm -rf "$PROFILE_DIR"
  printf 'Removed persistent Firefox profile: %s\n' "$PROFILE_DIR"
else
  printf 'Preserved Firefox profile: %s\n' "$PROFILE_DIR"
fi

printf 'Restored original launcher from: %s\n' "$BACKUP_FILE"
