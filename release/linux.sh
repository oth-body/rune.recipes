#!/bin/bash
# Usage: release/linux.sh <slug>   (Linux, Python 3.11+)
# Builds the Linux release tarball for a recipe app: its release binary, desktop entry, icon and
# an install script, in dist/release/<slug>/<version>/<Name>-<version>-linux-<arch>.tar.gz with
# SHA256SUMS beside it. The recipe supplies name and path; the app supplies Cargo.toml's version,
# assets/<id>.desktop and assets/icon.svg. Linux builds are for the architecture this runs on.
set +x
set -euo pipefail

die() { printf 'linux.sh: %s\n' "$*" >&2; exit 1; }
[[ $# == 1 && $1 =~ ^[a-z][a-z0-9-]{0,31}$ ]] || die "usage: release/linux.sh <slug>"
slug=$1
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
[[ -f "recipes/$slug.toml" ]] || die "no recipe for $slug"

# The recipe's name and source path, one per line.
{ read -r name; read -r project; } < <(python3 -I - "$slug" <<'PY'
import sys, tomllib
with open(f"recipes/{sys.argv[1]}.toml", "rb") as f:
    recipe = tomllib.load(f)
print(recipe["name"])
print(recipe["path"])
PY
)
[[ -d $project ]] || die "the recipe's path does not exist: $project"

manifest="$project/Cargo.toml"
[[ -f $manifest ]] || die "no Cargo.toml in $project"
{ read -r version; read -r binary; } < <(python3 -I - "$manifest" <<'PY'
import sys, tomllib
with open(sys.argv[1], "rb") as f:
    package = tomllib.load(f)["package"]
version = package["version"]
if not isinstance(version, str):
    sys.exit("the package inherits its version from a workspace; release/linux.sh reads a plain package.version")
print(version)
print(package["name"])
PY
)

desktop=$(find "$project/assets" -maxdepth 1 -name '*.desktop' -print -quit 2>/dev/null || true)
[[ -n $desktop ]] || die "$project/assets has no .desktop entry"
app_id=$(basename "$desktop" .desktop)
icon="$project/assets/icon.svg"
[[ -f $icon ]] || die "$project/assets/icon.svg is missing"

if command -v cargo-gc >/dev/null 2>&1; then (cd "$project" && cargo gc build --release); else (cd "$project" && cargo build --release); fi
exe="$project/target/release/$binary"
[[ -x $exe ]] || die "cargo did not leave $exe"

arch=$(uname -m)
out="$root/dist/release/$slug/$version"
mkdir -p "$out"
stage=$(mktemp -d "$out/.stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
dir="$stage/$name-$version-linux-$arch"
mkdir -p "$dir"
cp "$exe" "$dir/$binary"
cp "$desktop" "$dir/$app_id.desktop"
cp "$icon" "$dir/$app_id.svg"
sed -e "s|@NAME@|$name|g" -e "s|@BIN@|$binary|g" -e "s|@APP_ID@|$app_id|g" \
    "$root/release/linux-install.sh" > "$dir/install.sh"
chmod 755 "$dir/install.sh"

tarball="$out/$name-$version-linux-$arch.tar.gz"
rm -f "$tarball"
tar -C "$stage" -czf "$tarball" "$(basename "$dir")"
(cd "$out" && sha256sum "$(basename "$tarball")" > SHA256SUMS)
echo "Built $tarball"
echo "  install: tar -xzf $(basename "$tarball") && $(basename "$dir")/install.sh"
