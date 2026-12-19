# AtomDuckpad

A local, offline **DuckyScript payload IDE** for Hak5 Rubber Ducky–style USB HID devices.
Single self-contained HTML file — open it directly in a browser (no server, no network),
or serve the folder over `localhost`.

## Features

- **Editor** with DuckyScript syntax highlighting, line numbers and live stats.
- **Compiler** that produces a valid classic/DS2 `inject.bin`
  (2 bytes per keystroke; delays encoded as `00 <ms>` in 255 ms chunks).
- **Classic/DS2 command set**: `STRING`, `STRINGLN`, `DELAY`, `DEFAULT_DELAY`,
  `REPEAT`, `REM`, all single keys (`ENTER`, arrows, `F1`–`F12`, …) and modifier
  combos (`GUI r`, `CTRL ALT DELETE`, `ALT F4`, `CTRL-SHIFT-ESC`).
- **DuckyScript 3 control flow** (evaluated at compile time, flattened into keystrokes):
  `VAR`, `IF`/`ELSE_IF`/`ELSE`/`END_IF`, `WHILE`/`END_WHILE`,
  `FUNCTION`/`END_FUNCTION`, `DEFINE`, `$var` interpolation, and integer/boolean
  expressions (`+ - * / %`, `== != < > <= >=`, `&& || !`).
- **Keyboard layouts**: US, UK/GB, DE, FR (AZERTY), ES. US & GB are solid; DE/FR/ES
  carry a *verify on device* badge, and unmapped characters are flagged on compile
  rather than silently mis-typed.
- **Payload library** (browser localStorage), `.txt` import/export, examples.

## Usage

1. Open `index.html` in any browser.
2. Write your script, pick your keyboard layout.
3. Click **⬇ Compile inject.bin** and copy the downloaded file to the device's drive root.

## Not simulated

DuckyScript 3 features that only have meaning at device runtime are **not** faked:
random values, button/LED control, `WAIT_FOR_*`, and jitter. Flattening these to
fixed values at compile time would be misleading, so they are left out by design.
