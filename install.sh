#!/bin/sh
set -eu

KASM_HOME="${KASM_HOME:-/home/kasm-user}"
DESKTOP_FILE="${DESKTOP_FILE:-$KASM_HOME/Desktop/firefox-esr.desktop}"
FIREFOX_BIN="${FIREFOX_BIN:-$(command -v firefox-esr 2>/dev/null || true)}"
TESTING="${KASM_FIX_TESTING:-0}"
PROFILE_DIR="$KASM_HOME/.mozilla/firefox/root-kasm"
WRAPPER="$KASM_HOME/.local/bin/firefox-kasm"
BACKUP_DIR="$KASM_HOME/.local/share/kasm-backups"
BACKUP_FILE="$BACKUP_DIR/firefox-esr.desktop.bak-before-kasm-fix"

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[ "$TESTING" = "1" ] || [ "$(id -u)" -eq 0 ] || fail "Run as root (the affected Kasm Kali desktop normally already is root)."
[ -n "$FIREFOX_BIN" ] || fail "firefox-esr was not found. Install it before running this fix."
[ -x "$FIREFOX_BIN" ] || fail "Firefox binary is not executable: $FIREFOX_BIN"
[ -f "$DESKTOP_FILE" ] || fail "Firefox desktop launcher not found: $DESKTOP_FILE"

case "$KASM_HOME$FIREFOX_BIN" in
  *"'"*) fail "Paths containing single quotes are unsupported." ;;
esac

grep -q '^Exec=' "$DESKTOP_FILE" || fail "No Exec= line found in $DESKTOP_FILE"

install -d -m 755 "$KASM_HOME/.local/bin" "$BACKUP_DIR"
if [ "$TESTING" = "1" ]; then
  install -d -m 700 "$PROFILE_DIR"
else
  install -d -o root -g root -m 700 "$PROFILE_DIR"
fi

if [ ! -f "$BACKUP_FILE" ]; then
  cp -p "$DESKTOP_FILE" "$BACKUP_FILE"
fi

{
  printf '%s\n' '#!/bin/sh'
  printf "PROFILE='%s'\n" "$PROFILE_DIR"
  printf '%s\n' 'install -d -o root -g root -m 700 "$PROFILE"'
  printf "exec env HOME=/root XAUTHORITY='%s/.Xauthority' '%s' --profile \"\$PROFILE\" \"\$@\"\n" "$KASM_HOME" "$FIREFOX_BIN"
} > "$WRAPPER"
chmod 755 "$WRAPPER"

tmp="${DESKTOP_FILE}.kasm-fix.$$"
trap 'rm -f "$tmp"' EXIT HUP INT TERM
awk -v replacement="Exec=$WRAPPER %u" '
  BEGIN { replaced = 0 }
  /^Exec=/ && !replaced { print replacement; replaced = 1; next }
  { print }
  END { if (!replaced) exit 42 }
' "$DESKTOP_FILE" > "$tmp" || fail "Could not patch the desktop launcher."
cat "$tmp" > "$DESKTOP_FILE"
chmod +x "$DESKTOP_FILE"
rm -f "$tmp"
trap - EXIT HUP INT TERM

printf 'Installed Kasm Firefox launcher fix.\n'
printf 'Launcher: %s\n' "$DESKTOP_FILE"
printf 'Wrapper:  %s\n' "$WRAPPER"
printf 'Profile:  %s\n' "$PROFILE_DIR"
printf 'Backup:   %s\n' "$BACKUP_FILE"
printf 'Double-click the normal Firefox icon to verify it renders a page.\n'
