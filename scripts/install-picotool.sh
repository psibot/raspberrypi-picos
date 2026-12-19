#!/usr/bin/env bash
# Build and install picotool 2.x from the pico-sdk/ and picotool/ clones in this repo.
# Ubuntu / Kali / Debian. Run from anywhere: ./scripts/install-picotool.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDK="$ROOT/pico-sdk"
TOOL="$ROOT/picotool"

log() { printf '\e[1;36m[*]\e[0m %s\n' "$*"; }
die() { printf '\e[1;31m[!]\e[0m %s\n' "$*" >&2; exit 1; }

[[ -d "$SDK" ]]  || die "pico-sdk/ not found. git clone https://github.com/raspberrypi/pico-sdk.git \"$SDK\""
[[ -d "$TOOL" ]] || die "picotool/ not found. git clone https://github.com/raspberrypi/picotool.git \"$TOOL\""

log "Installing build dependencies"
sudo apt-get update -qq
sudo apt-get install -y build-essential cmake pkg-config libusb-1.0-0-dev git

log "Building picotool ($(git -C "$TOOL" describe --tags 2>/dev/null || echo unknown))"
# Wipe a stale build so a cache from another machine/glibc never gets reused
rm -rf "$TOOL/build"
cmake -S "$TOOL" -B "$TOOL/build" -DPICO_SDK_PATH="$SDK" -DCMAKE_BUILD_TYPE=Release
cmake --build "$TOOL/build" -j"$(nproc)"

log "Installing to /usr/local"
sudo cmake --install "$TOOL/build"

log "Installing udev rules (USB access without sudo)"
sudo install -m 0644 "$TOOL/udev/60-picotool.rules" /etc/udev/rules.d/60-picotool.rules
sudo udevadm control --reload-rules
sudo udevadm trigger

if ! id -nG "$USER" | grep -qw plugdev; then
  log "Adding $USER to plugdev (log out and back in afterwards)"
  sudo usermod -aG plugdev "$USER"
fi

log "Done: $(picotool version 2>/dev/null || echo 'picotool not on PATH, open a new shell')"
