#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

ROOT="$(mktemp -d)"
trap 'rm -rf "$ROOT"' EXIT HUP INT TERM
HOME_DIR="$ROOT/home/kasm-user"
DESKTOP="$HOME_DIR/Desktop/firefox-esr.desktop"
mkdir -p "$HOME_DIR/Desktop"
cat > "$DESKTOP" <<'EOF'
[Desktop Entry]
Type=Application
Name=Firefox ESR
Exec=/usr/lib/firefox-esr/firefox-esr %u
Terminal=false
EOF
chmod 755 "$DESKTOP"
cp "$DESKTOP" "$ROOT/original.desktop"

TRUE_BIN=/usr/bin/true
KASM_FIX_TESTING=1 KASM_HOME="$HOME_DIR" DESKTOP_FILE="$DESKTOP" FIREFOX_BIN="$TRUE_BIN" ./install.sh

grep -q "^Exec=$HOME_DIR/.local/bin/firefox-kasm %u$" "$DESKTOP"
test -x "$HOME_DIR/.local/bin/firefox-kasm"
test -d "$HOME_DIR/.mozilla/firefox/root-kasm"
test -f "$HOME_DIR/.local/share/kasm-backups/firefox-esr.desktop.bak-before-kasm-fix"
grep -q "HOME=/root" "$HOME_DIR/.local/bin/firefox-kasm"
grep -q "XAUTHORITY='$HOME_DIR/.Xauthority'" "$HOME_DIR/.local/bin/firefox-kasm"

# Idempotency: a second install must preserve the original backup.
TRUE_BIN=/usr/bin/true
KASM_FIX_TESTING=1 KASM_HOME="$HOME_DIR" DESKTOP_FILE="$DESKTOP" FIREFOX_BIN="$TRUE_BIN" ./install.sh
cmp "$ROOT/original.desktop" "$HOME_DIR/.local/share/kasm-backups/firefox-esr.desktop.bak-before-kasm-fix"

KASM_FIX_TESTING=1 KASM_HOME="$HOME_DIR" DESKTOP_FILE="$DESKTOP" ./uninstall.sh
cmp "$ROOT/original.desktop" "$DESKTOP"
test ! -e "$HOME_DIR/.local/bin/firefox-kasm"
test -d "$HOME_DIR/.mozilla/firefox/root-kasm"

printf 'All installer tests passed.\n'
