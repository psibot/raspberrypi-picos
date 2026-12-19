# Troubleshooting

## picotool / backup

| Symptom | Fix |
|---|---|
| `No accessible RP-series devices in BOOTSEL mode` | Not in BOOTSEL, a charge-only USB cable, or udev rules not loaded (`sudo udevadm trigger`, replug) |
| Works with `sudo` only | Not in `plugdev` yet — log out and back in |
| `GLIBC_… not found` running picotool | Binary built elsewhere — rerun `install-picotool.sh` (it wipes `build/`) |
| Pico 2 W not recognised | picotool 1.x on PATH — `which -a picotool`, remove the apt one |

## Board & CIRCUITPY

| Symptom | Fix |
|---|---|
| Copied files but nothing changed | Autoreload is **off** — **power-cycle** (unplug/replug). Ctrl-C/Ctrl-D over serial won't interrupt the blocking web loop |
| `CIRCUITPY` not found by `findmnt` | The drive is present but unmounted — `udisksctl mount -b /dev/sda1` |
| `cp` writes to `/` | `$DST` was empty because the drive wasn't mounted — mount it first |
| `[Errno 2] No such file/directory: <endpoint>` | Board is running old code that lacks that endpoint — copy the new files and **power-cycle** |

## Wi-Fi / connection

| Symptom | Fix |
|---|---|
| `Unknown failure 205` on connect | Blank/wrong Wi-Fi password in `_config` |
| `Unknown failure 1` on connect | Transient radio state — **full power cycle** (not a soft reboot); re-check the password |
| `Only IPv4 addresses supported` in AP mode | Fixed — the AP path now starts the AP first and falls back to the default IP (`192.168.4.1`) |

## Payloads

| Symptom | Fix |
|---|---|
| The ducky "types the script" instead of running it | You used classic DuckyScript — convert it with [AtomDuckpad](payloads.md) |
| Dropped / jumbled characters | Keystrokes too fast — raise `self.key_delay` in `atoms/hid.py` (default `0.01`) |
| Wrong symbols in a URL | Keyboard-layout mismatch — set the target's layout in AtomDucky settings |
