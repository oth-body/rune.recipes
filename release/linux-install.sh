#!/bin/sh
# Installs @NAME@ for the current user, or a prefix:
#   ./install.sh                      ~/.local
#   PREFIX=/usr/local sudo -E ./install.sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
PREFIX="${PREFIX:-$HOME/.local}"
DATA="$PREFIX/share"

install -Dm755 "$here/@BIN@" "$PREFIX/bin/@BIN@"
install -Dm644 "$here/@APP_ID@.svg" "$DATA/icons/hicolor/scalable/apps/@APP_ID@.svg"
mkdir -p "$DATA/applications"
# The entry runs the binary where this installed it, not wherever PATH finds one.
sed "s|^Exec=@BIN@|Exec=$PREFIX/bin/@BIN@|; s|^TryExec=@BIN@|TryExec=$PREFIX/bin/@BIN@|" \
    "$here/@APP_ID@.desktop" > "$DATA/applications/@APP_ID@.desktop"
chmod 644 "$DATA/applications/@APP_ID@.desktop"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DATA/applications" >/dev/null 2>&1 || true
fi
echo "Installed @NAME@: $PREFIX/bin/@BIN@"
