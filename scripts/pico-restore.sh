#!/usr/bin/env bash
# Write a backup image back to a Pico W / Pico 2 W and run it.
#
#   ./scripts/pico-restore.sh backups/atomducky_rp2040_20261219-123500.bin [device-selection args]
#
# Board must be in BOOTSEL mode. The image must come from the same chip
# (RP2040 image -> Pico W, RP2350 image -> Pico 2 W).
set -euo pipefail

log() { printf '\e[1;36m[*]\e[0m %s\n' "$*"; }
die() { printf '\e[1;31m[!]\e[0m %s\n' "$*" >&2; exit 1; }

[[ $# -ge 1 ]] || die "usage: $0 <image.bin|image.uf2> [picotool device-selection args]"
IMG="$1"; shift
SEL=("$@")
[[ -f "$IMG" ]] || die "no such file: $IMG"
command -v picotool >/dev/null || die "picotool not found, run ./scripts/install-picotool.sh"

# Checksum, if one was written next to the image
SUM="${IMG%.*}.sha256"
if [[ -f "$SUM" ]]; then
  log "Checking $(basename "$SUM")"
  ( cd "$(dirname "$SUM")" && grep " $(basename "$IMG")\$" "$(basename "$SUM")" | sha256sum -c - ) \
    || die "checksum mismatch, refusing to flash"
fi

INFO="$(picotool info -d "${SEL[@]}" 2>&1)" || die "No board found. Is it in BOOTSEL mode?\n$INFO"
if   grep -qi 'rp2350' <<<"$INFO"; then DEV=rp2350
elif grep -qi 'rp2040' <<<"$INFO"; then DEV=rp2040
else DEV=unknown; fi

case "$(basename "$IMG")" in
  *_rp2040_*) WANT=rp2040 ;;
  *_rp2350_*) WANT=rp2350 ;;
  *)          WANT=unknown ;;
esac

if [[ $WANT != unknown && $DEV != unknown && $WANT != "$DEV" ]]; then
  die "image is for $WANT but the connected board is $DEV"
fi

log "Flashing $(basename "$IMG") to $DEV board"
read -rp "This overwrites the board's flash. Continue? [y/N] " a
[[ $a == [yY] ]] || die "aborted"

picotool load -v -x "$IMG" "${SEL[@]}"
log "Done, board rebooted into the restored image"
