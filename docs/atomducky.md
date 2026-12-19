# The AtomDucky app

AtomDucky is a browser-controlled USB HID device (a wirelessly operated Rubber Ducky).
It runs on CircuitPython and serves a web UI from the Pico itself.

Source: [psibot/AtomDucky](https://github.com/psibot/AtomDucky) (fork of
[FLOCK4H/AtomDucky](https://github.com/FLOCK4H/AtomDucky)). The copy in `sources/AtomDucky/`
is themed to the AtomDuckpad palette and used by this toolkit.

## Boot flow

`boot.py` keeps the USB drive visible and host-writable and turns autoreload **off**
(so copying files does nothing until a power cycle). `code.py` reads `atoms/_config`,
runs any RUBBER-mode injection, connects to Wi-Fi (or starts an AP), then launches the
web server.

## Configuration — `atoms/_config`

```
IP=10.56.2.80
SSID=YourNetwork
PASSW=your-wifi-password
MODE=NORMAL
AP=FALSE
```

| Field | Meaning |
|---|---|
| `SSID` / `PASSW` | Wi-Fi network to join (client mode), **or** the AP's name/password in AP mode |
| `MODE` | `NORMAL` = web control only. `RUBBER` = inject the saved payload on every boot, then serve the UI |
| `AP` | `FALSE` = join `SSID`. `TRUE` = broadcast its own access point |
| `IP` | Last known address (updated automatically) |

!!! tip "AP password"
    In AP mode the password must be **8+ characters** (WPA2), or CircuitPython errors /
    makes an open network.

## The web UI

The server listens on **port 4774**. Reach it at `http://<board-ip>:4774`.

- **Status bar** (top): board model, CircuitPython version, SSID, `IP:port`, public IP,
  and — when a tunnel is active — a clickable `Tunnel …` link. See [Remote access](remote-access.md).
- **HID menu**: Inject / Modify / Single Payload, Live Keyboard, Templates, Rubber Mode.
- **BLE menu**: present but unsupported on this hardware — see [Bluetooth](ble.md).
- **AtomDuckpad**: an embedded offline DuckyScript IDE (see
  [Payloads](payloads.md) for how it relates to AtomDucky).

![AtomDucky HID menu on a Pico 2 W](images/hid-menu.png)
*HID menu: Inject, Modify and Single Payload, Live Keyboard, Templates Manager and Rubber
Mode. The public IP in the status bar is redacted.*

![AtomDucky Setup page](images/setup.png)
*Setup page: set the board IP for AP mode (leave it empty for the default).*

## Hardened web server

The request loop ignores empty/malformed requests and catches per-request errors, so a
stray browser preconnect or a bad request can't take the server down (it used to crash on
`request.splitlines()[0]`). Keystroke injection adds a small inter-key delay so fast hosts
don't drop characters.
