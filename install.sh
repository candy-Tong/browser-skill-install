#!/bin/sh
# Install one local release. No network requests, sudo, PATH changes or daemon startup.
set -eu

fail() { printf '%s\n' "$*" >&2; exit 1; }
[ "$#" -le 1 ] || fail 'Usage: sh install.sh [0.7.0|0.6.0|0.5.0]'
version=${1-0.7.0}
case "$version" in
    0.7.0|0.6.0|0.5.0) ;;
    *) fail "Unsupported version: $version" ;;
esac

case "$(uname -s)" in
    Darwin) system=apple-darwin ;;
    Linux)  system=unknown-linux-musl ;;
    *) fail 'Use install.ps1 on Windows. Supported Unix systems: macOS, Linux.' ;;
esac
case "$(uname -m)" in
    arm64|aarch64) arch=aarch64 ;;
    x86_64|amd64)  arch=x86_64 ;;
    *) fail "Unsupported architecture: $(uname -m)" ;;
esac

root=$(CDPATH='' cd "$(dirname "$0")" && pwd)
relative="cli/$version/bsk-v$version-$arch-$system.tar.gz"
archive="$root/$relative"
[ -f "$archive" ] || fail "Missing $archive"
expected=$(awk -v path="$relative" '$2 == path {print $1}' "$root/SHA256SUMS")
[ "${#expected}" -eq 64 ] || fail "Missing or invalid checksum for $relative"
if command -v sha256sum >/dev/null 2>&1; then
    digest=$(sha256sum < "$archive")
else
    digest=$(shasum -a 256 < "$archive")
fi
[ "${digest%% *}" = "$expected" ] || fail "SHA-256 mismatch: $relative"

dest=${BSK_INSTALL_DIR:-"$HOME/.local/bin"}
case "$dest" in /*) ;; *) dest="$PWD/$dest" ;; esac
mkdir -p "$dest"
tmp=$(mktemp -d "$dest/.bsk.XXXXXXXX")
trap 'rm -f "$tmp/bsk"; rmdir "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
tar -xOzf "$archive" bsk > "$tmp/bsk"
chmod 755 "$tmp/bsk"
target="$dest/bsk"
if [ -e "$target" ] || [ -L "$target" ]; then
    if [ ! -L "$target" ] && [ -f "$target" ] && [ -x "$target" ] && cmp -s "$tmp/bsk" "$target"; then
        printf 'Already installed: %s (%s)\n' "$target" "$version"
        exit 0
    fi
    fail "Refusing to replace $target. Set BSK_INSTALL_DIR to a different directory."
fi
ln "$tmp/bsk" "$target"
printf 'Installed bsk %s (%s) at %s\n' "$version" "$arch-$system" "$target"
