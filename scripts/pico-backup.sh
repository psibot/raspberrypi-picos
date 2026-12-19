#!/usr/bin/env bash
# Full flash backup of a Raspberry Pi Pico W (RP2040) or Pico 2 W (RP2350).
#
#   ./scripts/pico-backup.sh <name> [extra picotool device-selection args]
#   ./scripts/pico-backup.sh atomducky
#   ./scripts/pico-backup.sh atomducky -f          # reboot a running board into BOOTSEL first
#   ./scripts/pico-backup.sh pico2w --ser E6614103E7
#
# Board must be in BOOTSEL mode (hold BOOTSEL while plugging in), unless you pass -f
# and the firmware supports the USB reset interface (Pico SDK stdio_usb does,
# CircuitPython/MicroPython usually don't).
#
# Writes to backups/:
#   <name>_<chip>_<date>.bin         raw full-flash image
#   <name>_<chip>_<date>.uf2         same image as UF2 (drag-and-drop restore)
#   <name>_<chip>_<date>.info.txt    picotool info -a output
#   <name>_<chip>_<date>.sha256      checksums of the above
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/backups"

log() { printf '\e[1;36m[*]\e[0m %s\n' "$*"; }
die() { printf '\e[1;31m[!]\e[0m %s\n' "$*" >&2; exit 1; }

[[ $# -ge 1 ]] || die "usage: $0 <name> [picotool device-selection args]"
NAME="$1"; shift
SEL=("$@")

command -v picotool >/dev/null || die "picotool not found, run ./scripts/install-picotool.sh"
picotool version | grep -qE 'v?2\.' || die "picotool 2.x required (found: $(picotool version))"

mkdir -p "$OUT"

log "Reading device info"
INFO="$(picotool info -a "${SEL[@]}" 2>&1)" || die "No board found. Is it in BOOTSEL mode?\n$INFO"

if   grep -qi 'rp2350' <<<"$INFO"; then CHIP=rp2350
elif grep -qi 'rp2040' <<<"$INFO"; then CHIP=rp2040
else CHIP=unknown; fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BASE="$OUT/${NAME}_${CHIP}_${STAMP}"

printf '%s\n' "$INFO" > "$BASE.info.txt"
log "Chip: $CHIP  ->  $(basename "$BASE").*"

log "Saving full flash (bin)"
picotool save -a -v "$BASE.bin" "${SEL[@]}"

log "Saving full flash (uf2)"
picotool save -a -v "$BASE.uf2" "${SEL[@]}"

( cd "$OUT" && sha256sum "$(basename "$BASE").bin" "$(basename "$BASE").uf2" "$(basename "$BASE").info.txt" > "$(basename "$BASE").sha256" )

SIZE=$(stat -c %s "$BASE.bin")
log "Done. Flash image: $((SIZE / 1024)) KiB"
case "$CHIP:$SIZE" in
  rp2040:2097152|rp2350:4194304) ;;
  *) printf '\e[1;33m[?]\e[0m Unexpected size for %s (Pico W = 2048 KiB, Pico 2 W = 4096 KiB)\n' "$CHIP" ;;
esac
