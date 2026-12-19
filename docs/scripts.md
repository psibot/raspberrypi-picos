# Scripts reference

All scripts live in `scripts/` and run on your computer (not the Pico).

| Script | What it does |
|---|---|
| `install-picotool.sh` | Builds & installs picotool 2.x from the repo's `pico-sdk/` and `picotool/`, with udev rules. See [Install picotool](install-picotool.md). |
| `pico-backup.sh <name>` | Full flash dump → `.bin` + `.uf2` + `picotool info` + SHA-256. Detects the chip. See [Backup & restore](backup-restore.md). |
| `pico-restore.sh <image>` | Verifies the checksum and chip, then flashes an image back. |
| `atomducky-install.sh [dst]` | Copies the AtomDucky app onto a CIRCUITPY drive (Pico W or Pico 2 W), preserving `_config`. `--no-ble`, `--update`. See [Pico 2 W](pico2w.md). |
| `atomducky-tunnel.sh <ip>` | ngrok tunnel to the Pico's `IP:4774`, pushes the URL to the status bar. See [Remote access](remote-access.md). |
| `atomduckpad.py <file>` | Converts classic DuckyScript → AtomDucky token format. See [Payloads](payloads.md). |

## Config files

- `scripts/ngrok.env.example` → copy to `scripts/ngrok.env` (gitignored) for tunnel settings.
