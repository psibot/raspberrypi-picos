# Payloads & AtomDuckpad

AtomDucky does **not** use classic DuckyScript. It has its own token stream: plain text
is typed literally, and special keys are `<TOKEN>` with **no spaces inside**.

## Token reference

| Token | Action |
|---|---|
| `text` | typed literally (letters, digits, symbols, spaces) |
| `<timeN>` | wait N seconds — `<time1.5>` |
| `<RET>` | Enter / Return |
| `<SPC>` | Space (useful inside a combo) |
| `<TAB>` `<ESC>` `<BSC>` | Tab, Escape, Backspace |
| `<HOE>` `<PGU>` `<PGD>` `<INS>` | Home, PageUp, PageDown, Insert |
| `<ARU>` `<ARD>` `<ARL>` `<ARR>` | Up / Down / Left / Right arrows |
| `<SCR>` `<APP>` | PrintScreen, Menu/App |
| `<GUI>` / `<WIN>` / `<CMD>` | tap the GUI/Win/Cmd key alone |
| `<CTL>` | tap Ctrl alone |
| `<LOOP>` | repeat the whole payload (use timers!) |

**Held modifiers** (wrap a key for a combo):
`<CTRL>` `<CTRR>` `<LALT>` `<RALT>` `<LSHT>` `<RSHT>` `<GCMD>` (GUI held) `<CAPS>`.

```
<GCMD>r<GCMD>          # Win/Cmd + R
<CTRL>l<CTRL>          # Ctrl + L (focus address bar)
<GCMD><SPC><GCMD>      # Cmd + Space (macOS Spotlight)
```

### Example — open Firefox and play a video

=== "Windows"
    ```
    <time2><GCMD>r<GCMD><time0.8>firefox https://www.youtube.com/watch?v=1BrMBtyKb6M<RET>
    ```
=== "macOS"
    ```
    <time2><GCMD><SPC><GCMD><time0.8>Firefox<RET><time3><GCMD>t<GCMD><time0.8>https://www.youtube.com/watch?v=1BrMBtyKb6M<RET>
    ```
=== "Linux (GNOME)"
    ```
    <time2><GUI><time0.8>firefox<RET><time4><CTRL>l<CTRL><time0.6>https://www.youtube.com/watch?v=1BrMBtyKb6M<RET>
    ```

Paste into **Modify Payload**, save, then **Inject**.

!!! note "Keyboard layout"
    Keystrokes use US-layout keycodes by default. On an AZERTY/QWERTZ target the URL's
    `: / ? =` come out wrong — set the matching layout in AtomDucky's settings.

## AtomDuckpad — convert from classic DuckyScript

`scripts/atomduckpad.py` turns a classic DuckyScript file into the token format above, so
you can author in the familiar syntax:

```bash
./scripts/atomduckpad.py payload.txt            # print the AtomDucky payload
cat payload.txt | ./scripts/atomduckpad.py
./scripts/atomduckpad.py payload.txt -o atom.txt
```

This classic DuckyScript:

```
DELAY 1500
GUI r
DELAY 700
STRING firefox https://www.youtube.com/watch?v=1BrMBtyKb6M
ENTER
```

becomes:

```
<time1.5><GCMD>r<GCMD><time0.7>firefox https://www.youtube.com/watch?v=1BrMBtyKb6M<RET>
```

It handles `STRING` / `STRINGLN`, `DELAY`, `DEFAULT_DELAY`, `REPEAT`, `ENTER`, modifier
combos and common keys. Keys AtomDucky can't produce — `END`, `DELETE`, `F1`–`F12`, and
combos needing them — are skipped with a warning on stderr. Output is one line (AtomDucky
joins payload lines with no separator).

!!! note "Two AtomDuckpad tools"
    **AtomDuckpad** is also the embedded browser IDE (`sources/AtomDuckpad/`). It currently
    compiles classic DuckyScript to a Hak5 `inject.bin`, while this CLI (`atomduckpad.py`)
    emits AtomDucky's token format. Wiring the IDE to emit tokens and push them to the board
    is a planned next step.

![AtomDuckpad offline DuckyScript IDE](images/atomduckpad-ide.png)
*AtomDuckpad: the offline IDE compiling a classic DuckyScript example to a 134-byte
`inject.bin`, with a byte preview. The public IP in the status bar is redacted.*
