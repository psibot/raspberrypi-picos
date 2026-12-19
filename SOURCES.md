# Sources

## Boards

| | Link |
|---|---|
| Pico W product brief and datasheet | https://datasheets.raspberrypi.com/picow/pico-w-datasheet.pdf |
| Pico 2 W datasheet | https://datasheets.raspberrypi.com/picow/pico-2-w-datasheet.pdf |
| Pico family documentation (all boards) | https://www.raspberrypi.com/documentation/microcontrollers/pico-series.html |
| Connecting to the internet with Pico W (CYW43) | https://datasheets.raspberrypi.com/picow/connecting-to-the-internet-with-pico-w.pdf |

## Chips

| | Link |
|---|---|
| RP2040 datasheet (boot ROM, BOOTSEL, flash/XIP) | https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf |
| RP2350 datasheet (boot ROM, OTP, secure boot, partition tables) | https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf |
| Microcontroller documentation hub | https://www.raspberrypi.com/documentation/microcontrollers/ |

## Tools

| | Link |
|---|---|
| picotool (source, full `help` output in README) | https://github.com/raspberrypi/picotool |
| Pico SDK | https://github.com/raspberrypi/pico-sdk |
| Getting started with Pico (SDK setup, picotool, SWD) | https://datasheets.raspberrypi.com/pico/getting-started-with-pico.pdf |
| Pico C/C++ SDK book | https://datasheets.raspberrypi.com/pico/raspberry-pi-pico-c-sdk.pdf |
| UF2 format spec and family IDs | https://github.com/microsoft/uf2 |
| OpenOCD (Raspberry Pi fork, SWD dumps via Debug Probe) | https://github.com/raspberrypi/openocd |
| Raspberry Pi Debug Probe | https://www.raspberrypi.com/documentation/microcontrollers/debug-probe.html |
| mpremote (MicroPython file copy) | https://docs.micropython.org/en/latest/reference/mpremote.html |

## Firmware

| | Link |
|---|---|
| CircuitPython for Pico W | https://circuitpython.org/board/raspberry_pi_pico_w/ |
| CircuitPython for Pico 2 W | https://circuitpython.org/board/raspberry_pi_pico2_w/ |
| MicroPython for Pico W | https://micropython.org/download/RPI_PICO_W/ |
| MicroPython for Pico 2 W | https://micropython.org/download/RPI_PICO2_W/ |
| `flash_nuke.uf2` (erase whole flash, Pico W) | https://datasheets.raspberrypi.com/soft/flash_nuke.uf2 |

## My repos (in `sources/`)

| | Local | GitHub | Upstream |
|---|---|---|---|
| AtomDucky, the firmware in `backups/atomducky_full_backup.*` | [`sources/AtomDucky/`](sources/AtomDucky/) | https://github.com/psibot/AtomDucky | fork of [FLOCK4H/AtomDucky](https://github.com/FLOCK4H/AtomDucky) |
| AtomDuckpad, offline DuckyScript payload IDE, embedded in the AtomDucky UI | [`sources/AtomDuckpad/`](sources/AtomDuckpad/) | in this repo | |
