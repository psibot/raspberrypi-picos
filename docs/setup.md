# Get the code

The toolkit lives at **[github.com/psibot/raspberrypi-picos](https://github.com/psibot/raspberrypi-picos)**.
It's also the `raspberrypi-picos/` submodule of
[attackframeOS-scripts](https://github.com/psibot/attackframeOS-scripts).

## Clone

=== "Standalone"

    ```bash
    git clone https://github.com/psibot/raspberrypi-picos.git
    cd raspberrypi-picos
    git submodule update --init      # pico-sdk + picotool, pinned at 2.3.1
    ```

=== "Inside attackframeOS-scripts"

    ```bash
    git clone https://github.com/psibot/attackframeOS-scripts.git
    cd attackframeOS-scripts
    git submodule update --init raspberrypi-picos
    cd raspberrypi-picos
    git submodule update --init      # pico-sdk + picotool
    ```

!!! tip "Skip `--recursive`"
    picotool only needs the top-level `pico-sdk/`. pico-sdk's own submodules (tinyusb,
    cyw43-driver, lwip, btstack, ...) add hundreds of MB and aren't used here, so run
    `git submodule update --init` without `--recursive`.

## Set up

1. **Install picotool 2.x** (builds against the pinned pico-sdk, adds udev rules and the
   `plugdev` group):

    ```bash
    ./scripts/install-picotool.sh
    picotool version             # expect: picotool v2.3.1 ...
    ```

    Log out and back in once so picotool works without `sudo`. Details:
    [Install picotool](install-picotool.md).

2. **Back up the board** before changing anything. Hold BOOTSEL, plug it in, then:

    ```bash
    ./scripts/pico-backup.sh mypico     # name used for the dump files
    ```

    See [Backup & restore](backup-restore.md).

3. **Install AtomDucky** on a Pico 2 W: [AtomDucky on a Pico 2 W](pico2w.md).

4. **Optional: remote access.** Copy `scripts/ngrok.env.example` to `scripts/ngrok.env`
   and add your token. That file is git-ignored. See [Remote access](remote-access.md).

## Repo layout

| Path | What |
|---|---|
| `scripts/` | Backup, restore, install, tunnel and `atomduckpad.py`. See [Scripts](scripts.md). |
| `backups/` | Flash dumps. Images (`*.bin`, `*.uf2`) are git-ignored, checksums and info are tracked. |
| `sources/` | AtomDucky and AtomDuckpad source. See [Sources](sources.md). |
| `pico-sdk/`, `picotool/` | Submodules, both 2.3.1. |
| `docs/`, `mkdocs.yml` | This site. |

## Contribute

Issues and pull requests go to
[psibot/raspberrypi-picos](https://github.com/psibot/raspberrypi-picos). Every docs page
has an edit button that opens it on GitHub.
