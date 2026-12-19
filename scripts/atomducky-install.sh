#!/usr/bin/env bash
# Install (or update) the AtomDucky app onto a CircuitPython board's CIRCUITPY drive.
# Works for Pico W and Pico 2 W alike — the app is portable CircuitPython + web files.
# It does NOT flash CircuitPython itself: install the matching CircuitPython UF2 first
# (see README, "Running AtomDucky on a Pico 2 W").
#
#   ./scripts/atomducky-install.sh                 # auto-detect CIRCUITPY, BLE version
#   ./scripts/atomducky-install.sh /media/me/CIRCUITPY
#   ./scripts/atomducky-install.sh --no-ble        # install the no-BLE version
#   ./scripts/atomducky-install.sh --update        # only refresh web files (index/atomduckpad/static)
#
# By default it preserves an existing atoms/_config (your SSID / mode / IP) on the board.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VARIANT=AtomDucky            # BLE build; --no-ble switches to AtomDucky_no_ble
UPDATE_ONLY=0
DST=""

log()  { printf '\e[1;36m[*]\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m[?]\e[0m %s\n' "$*"; }
die()  { printf '\e[1;31m[!]\e[0m %s\n' "$*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-ble)  VARIANT=AtomDucky_no_ble ;;
    --ble)     VARIANT=AtomDucky ;;
    --update)  UPDATE_ONLY=1 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    -*)        die "unknown option: $1" ;;
    *)         DST="$1" ;;
  esac
  shift
done

SRC="$ROOT/sources/AtomDucky/$VARIANT"
[[ -f "$SRC/code.py" ]] || die "app not found at $SRC (is sources/AtomDucky checked out?)"

# Find the CIRCUITPY drive if not given
if [[ -z "$DST" ]]; then
  DST="$(findmnt -nro TARGET -S LABEL=CIRCUITPY 2>/dev/null | head -1 || true)"
  [[ -n "$DST" ]] || die "No CIRCUITPY drive found. Plug the board in (not BOOTSEL) and pass the path, e.g. $0 /media/$USER/CIRCUITPY"
fi
[[ -d "$DST" ]] || die "not a directory: $DST"

# Guard: make sure this really looks like a CircuitPython drive, not some random folder
if [[ ! -e "$DST/boot_out.txt" && ! -e "$DST/code.py" && ! -e "$DST/boot.py" ]]; then
  die "$DST has no boot_out.txt / code.py — refusing to write (is it really the CIRCUITPY drive?)"
fi

if [[ -e "$DST/boot_out.txt" ]]; then
  log "Target board: $(head -1 "$DST/boot_out.txt")"
fi
log "Installing '$VARIANT' from $SRC"
log "        to $DST"

copy() { cp -r "$SRC/$1" "$DST/"; }

if [[ $UPDATE_ONLY -eq 1 ]]; then
  log "Update mode: refreshing web files only"
  copy index.html; copy atomduckpad.html; copy static
else
  # Preserve the board's own config across a full install
  CFG="$DST/atoms/_config"
  SAVED=""
  if [[ -f "$CFG" ]]; then
    SAVED="$(mktemp)"; cp "$CFG" "$SAVED"; warn "Preserving existing atoms/_config"
  fi
  for item in boot.py code.py index.html atomduckpad.html atoms static lib; do
    log "  + $item"; copy "$item"
  done
  if [[ -n "$SAVED" ]]; then cp "$SAVED" "$CFG"; rm -f "$SAVED"; log "Restored your _config"; fi
fi

sync
log "Done. Now reload the board: Ctrl-D in the REPL (tio /dev/ttyACM0), or unplug/replug."
warn "First boot: watch 'tio /dev/ttyACM0' for ImportError (library mismatch) or BLE errors."
