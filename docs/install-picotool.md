# Install picotool

picotool **2.x** is required — 1.x (what older Ubuntu/Kali `apt` ships) only knows the
RP2040 and cannot talk to the Pico 2 W's RP2350.

## With the repo script

The repo pins `pico-sdk/` and `picotool/` (both 2.3.1) as submodules. Clone with
submodules first. See [Get the code](setup.md).

```bash
./scripts/install-picotool.sh
picotool version        # expect: picotool v2.3.1 ...
```

The script installs build dependencies, builds picotool against `pico-sdk/`, installs it
to `/usr/local`, drops `60-picotool.rules` into `/etc/udev/rules.d/`, and adds you to the
`plugdev` group. Log out and back in once so picotool works without `sudo`.

!!! note "Stale prebuilt binary"
    A `picotool/build/picotool` committed from another machine may fail with
    `GLIBC_… not found`. The install script wipes `build/` and rebuilds, which fixes it.

## By hand

```bash
sudo apt install build-essential cmake pkg-config libusb-1.0-0-dev git
git clone https://github.com/raspberrypi/pico-sdk.git
git clone https://github.com/raspberrypi/picotool.git
cmake -S picotool -B picotool/build -DPICO_SDK_PATH="$PWD/pico-sdk"
cmake --build picotool/build -j"$(nproc)"
sudo cmake --install picotool/build
```
