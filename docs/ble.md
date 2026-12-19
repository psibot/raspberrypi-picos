# Bluetooth (BLE)

The Pico 2 W (and Pico W) **hardware** has Bluetooth 5.2 via the CYW43439 — but
**CircuitPython can't use it**. From the CircuitPython docs: *Pico W boards do not support
BLE using the on-board CYW43 co-processor, but do support using an external AirLift.*

So `_bleio.adapter` is `None` on these boards. The module imports (AtomDucky loads), but
there is no adapter behind it — CircuitPython drives the CYW43's Wi-Fi only, not its
Bluetooth.

## What this means

- **Wi-Fi + HID (the whole web UI, payloads, Rubber Ducky mode): fully working.**
- **BLE attacks (Samsung spam, Sour Apple): not possible** on this board under CircuitPython.

The BLE menu shows a note explaining this, and the `/handle_ble` endpoint returns a clear
*"BLE unavailable"* message instead of crashing.

## Options to actually get BLE

1. **External AirLift ESP32 co-processor** — CircuitPython supports BLE through it.
2. **MicroPython**, which does drive the CYW43's Bluetooth — but AtomDucky is written for
   CircuitPython, so that's a different tool/port, not a drop-in.
3. Use the board as a **Wi-Fi HID ducky** and ignore the BLE menu.
