# Running AtomDucky on a Pico 2 W

A flash backup **can't move between chips**: the `.bin`/`.uf2` holds RP2040-compiled
firmware, and the Pico 2 W's RP2350 (Cortex-M33) can't run it — `pico-restore.sh`
refuses the cross-chip load on purpose. Install the app fresh instead. AtomDucky is
portable CircuitPython + web files, and its `lib/` is pure-bytecode `.mpy`, so the same
files run on either board as long as the CircuitPython major line matches.

## 1. Flash CircuitPython for the Pico 2 W

Hold BOOTSEL, plug in (drive `RP2350`), then drag on the `raspberry_pi_pico2_w` build
from [circuitpython.org](https://circuitpython.org/board/raspberry_pi_pico2_w/) — the
same **11.x** line as the Pico W, so the bundled `lib/` stays compatible. It reboots as
`CIRCUITPY`.

## 2. Install the app

```bash
./scripts/atomducky-install.sh            # auto-detects CIRCUITPY, BLE build
./scripts/atomducky-install.sh --no-ble   # no-BLE build
./scripts/atomducky-install.sh --update   # only refresh web files after a theme change
```

The script refuses anything that isn't a CircuitPython drive and preserves an existing
`atoms/_config`.

## 3. Reload and watch the first boot

Autoreload is off, so **power-cycle** (unplug/replug) after copying. Then:

```bash
tio /dev/ttyACM0
```

- An `ImportError` means one library needs the matching version from the Adafruit
  CircuitPython Bundle (`adafruit_hid`, `adafruit_requests`, `adafruit_connection_manager`,
  `adafruit_irremote`, `adafruit_sdcard`, `neopixel`) — drop fresh copies into `lib/`.
- Wi-Fi **and** BLE both initialise on the CYW43 radio (same as the Pico W). See
  [Bluetooth](ble.md) for what BLE can and can't do here.

## 4. Configure and back up

Set SSID / mode / AP through the web UI (or an `atoms/_config`), then take a backup of
the new board:

```bash
./scripts/pico-backup.sh pico2w
```

!!! info "Board differences handled in code"
    The stock Pico 2 W exposes no `board.NEOPIXEL` or `board.BTN`, so `buttons.py` detects
    their absence and no-ops (status LED off, button reads "released"). The same code runs
    on a board that does have them.
