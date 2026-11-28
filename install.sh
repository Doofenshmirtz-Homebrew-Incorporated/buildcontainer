#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

REPO_URL="${OUNCE_REPO_URL:-https://pkg.ouncebrew.org}"
SIGNING_KEY=DFEAE7FA965D1E6C0D41D4D75DB9FDBFA4A4DE29
PACKAGES="libounce ouncevk libkaihen"

is_windows() {
    case "$(uname -s)" in
    MINGW* | MSYS*) return 0 ;;
    *) return 1 ;;
    esac
}

as_root() {
    if [ "$(id -u)" -eq 0 ] || is_windows; then
        "$@"
    else
        sudo "$@"
    fi
}

download() {
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL -o "$2" "$1"
    elif command -v wget >/dev/null 2>&1; then
        wget -q -O "$2" "$1"
    else
        echo "install.sh: curl or wget is needed" >&2
        exit 1
    fi
}

if command -v dkp-pacman >/dev/null 2>&1; then
    PACMAN=dkp-pacman
    PACMAN_KEY=dkp-pacman-key
    PACMAN_CONF=/opt/devkitpro/pacman/etc/pacman.conf
elif command -v pacman >/dev/null 2>&1 && pacman -Sl dkp-libs >/dev/null 2>&1; then
    PACMAN=pacman
    PACMAN_KEY=pacman-key
    PACMAN_CONF=/etc/pacman.conf
else
    echo "install.sh: devkitPro pacman is not installed" >&2
    exit 1
fi

echo "Adding the [ounce] signing key $SIGNING_KEY"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
download "$REPO_URL/ounce.gpg" "$work/ounce.gpg"
as_root "$PACMAN_KEY" --add "$work/ounce.gpg"
as_root "$PACMAN_KEY" --lsign-key "$SIGNING_KEY"

if ! grep -q '^\[ounce\]' "$PACMAN_CONF"; then
    echo "Adding [ounce] to $PACMAN_CONF"
    printf '\n[ounce]\nServer = %s\n' "$REPO_URL" | as_root tee -a "$PACMAN_CONF" >/dev/null
fi

overwrite="--overwrite /opt/devkitpro/libounce/* --overwrite /opt/devkitpro/portlibs/switch2/*"
overwrite="$overwrite --overwrite /opt/devkitpro/switch2vars.sh"

echo "Installing $PACKAGES"
set -f
# shellcheck disable=SC2086
as_root "$PACMAN" -Sy --needed --noconfirm $overwrite $PACKAGES || {
    awk '/^\[dkp-/{skip=1;next} /^\[/{skip=0} !skip' "$PACMAN_CONF" > /tmp/ounce-only.conf
    as_root "$PACMAN" --config /tmp/ounce-only.conf -Sy --needed --noconfirm $overwrite $PACKAGES
}
set +f
if [ -f /opt/devkitpro/ounce-devkit-version.txt ]; then
    as_root rm -f /opt/devkitpro/ounce-devkit-version.txt
fi
"$PACMAN" -Q $PACKAGES
