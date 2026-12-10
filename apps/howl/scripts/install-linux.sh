#!/bin/sh
# Installs Howl for the current user (or a prefix): the release binary, its icon and a desktop
# entry, so the app launcher lists it and WAV files open in it.
#
#   scripts/install-linux.sh                    ~/.local
#   PREFIX=/usr/local scripts/install-linux.sh  system-wide (run as root or with sudo)
set -eu
cd "$(dirname "$0")/.."

PREFIX="${PREFIX:-$HOME/.local}"
DATA="$PREFIX/share"

if command -v cargo-gc >/dev/null 2>&1; then cargo gc build --release; else cargo build --release; fi

install -Dm755 target/release/howl "$PREFIX/bin/howl"
install -Dm644 assets/icon.svg "$DATA/icons/hicolor/scalable/apps/dev.vogel.howl.svg"
mkdir -p "$DATA/applications"
# The entry runs the binary where this installed it, not wherever PATH finds one.
sed "s|^Exec=howl|Exec=$PREFIX/bin/howl|; s|^TryExec=howl|TryExec=$PREFIX/bin/howl|" \
    assets/dev.vogel.howl.desktop > "$DATA/applications/dev.vogel.howl.desktop.tmp"
chmod 644 "$DATA/applications/dev.vogel.howl.desktop.tmp"
mv "$DATA/applications/dev.vogel.howl.desktop.tmp" "$DATA/applications/dev.vogel.howl.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DATA/applications" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q "$DATA/icons/hicolor" >/dev/null 2>&1 || true
fi
echo "Installed Howl: $PREFIX/bin/howl"
echo "  $DATA/applications/dev.vogel.howl.desktop"
echo "  $DATA/icons/hicolor/scalable/apps/dev.vogel.howl.svg"
