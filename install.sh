#!/bin/sh
# Loits for Mac: installs the Loits app and the folder sync, then signs you in.
#   curl -fsSL https://thekadka.github.io/loits/install.sh | sh
set -e

DL=https://github.com/thekadka/loits/releases/latest/download

if [ "$(uname)" != "Darwin" ]; then
  echo "This installer is for Mac. On other computers, use Loits in the browser: https://thekadka.github.io/loits/"
  exit 1
fi
case "$(uname -m)" in
  arm64) BIN=loits-macos-arm64 ;;
  *) BIN=loits-macos-x64 ;;
esac

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "→ Downloading the Loits app…"
curl -fsSL "$DL/Loits.app.zip" -o "$TMP/Loits.app.zip"
ditto -x -k "$TMP/Loits.app.zip" "$TMP"
APPS=/Applications
if ! { rm -rf "$APPS/Loits.app" 2>/dev/null; mv "$TMP/Loits.app" "$APPS/" 2>/dev/null; }; then
  APPS="$HOME/Applications"; mkdir -p "$APPS"; rm -rf "$APPS/Loits.app"; mv "$TMP/Loits.app" "$APPS/"
fi
echo "  ✓ $APPS/Loits.app"

echo "→ Downloading the folder sync…"
mkdir -p "$HOME/.loits/bin"
curl -fsSL "$DL/$BIN" -o "$HOME/.loits/bin/loits.new"
chmod +x "$HOME/.loits/bin/loits.new"
mv "$HOME/.loits/bin/loits.new" "$HOME/.loits/bin/loits"
LOITS="$HOME/.loits/bin/loits"
echo "  ✓ $LOITS"

if "$LOITS" status 2>/dev/null | grep -q "not logged in"; then
  echo ""
  "$LOITS" login </dev/tty
fi
"$LOITS" install

open "$APPS/Loits.app"
echo ""
echo "✓ Done. Loits is in your Applications folder, and your pages are in ~/Loits."
echo "  To let Claude work with them, open the ~/Loits folder in Claude Code or Claude Cowork."
