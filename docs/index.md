# Raspberry Pi Picos — AtomDucky Toolkit

Backup, restore and tooling for the Raspberry Pi Pico boards used with
**attackframeOS** (AtomDucky, AtomDuckpad and friends).

Source: **[psibot/raspberrypi-picos](https://github.com/psibot/raspberrypi-picos)** on
GitHub. It's also included in
[attackframeOS-scripts](https://github.com/psibot/attackframeOS-scripts) as the
`raspberrypi-picos/` submodule. Start with **[Get the code](setup.md)**.

A Pico has no disk — only one onboard QSPI flash chip. A backup is therefore a raw
dump of that chip (`.bin`), plus the same data as a `.uf2` for drag-and-drop restore.
It is **not** an ISO: ISO 9660 is a CD/DVD filesystem and nothing on a Pico boots from it.

| Board | Chip | Flash | BOOTSEL drive | UF2 family |
|---|---|---|---|---|
| Pico W | RP2040 (Cortex-M0+) | 2 MB | `RPI-RP2` | `rp2040` (`0xe48bff56`) |
| Pico 2 W | RP2350 (Cortex-M33 / Hazard3) | 4 MB | `RP2350` | `rp2350-arm-s` / `rp2350-riscv` |

## What's here

- **[Get the code](setup.md)** — clone the repo and set it up.
- **[Install picotool](install-picotool.md)** — build picotool 2.x (required for the RP2350).
- **[Backup & restore](backup-restore.md)** — full-flash dumps and restores.
- **[AtomDucky on a Pico 2 W](pico2w.md)** — install the app fresh on the new board.
- **[The AtomDucky app](atomducky.md)** — web UI, config, modes, status bar.
- **[Payloads & AtomDuckpad](payloads.md)** — AtomDucky's token format and the classic-DuckyScript converter.
- **[Remote access](remote-access.md)** — reach the UI from anywhere via ngrok.
- **[Bluetooth](ble.md)** — why BLE attacks don't run on these boards.
- **[Scripts reference](scripts.md)** · **[Sources](sources.md)** · **[Troubleshooting](troubleshooting.md)**

## Preview these docs

From a clone of the repo:

```bash
pip install -r requirements.txt
mkdocs serve      # http://127.0.0.1:8000
mkdocs build      # static site into ./site
```
