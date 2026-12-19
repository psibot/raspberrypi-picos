import board
import digitalio

# Status NeoPixel and mode button.
#
# The original AtomDucky targets a board that exposes board.NEOPIXEL and
# board.BTN. A bare Pico W / Pico 2 W has neither, so each is made optional:
# with the hardware present it behaves exactly as before; without it, the
# status-colour calls become no-ops and the button always reads "released"
# (False) so it never falsely stops a BLE attack. The web UI is the control
# path either way.


class _NoPixel:
    """Stand-in NeoPixel for boards with no onboard pixel."""
    def fill(self, *_):
        pass

    def __setitem__(self, *_):
        pass

    def show(self):
        pass


class _NoButton:
    """Stand-in button that always reads released."""
    value = False


def _make_pixel():
    pin = getattr(board, "NEOPIXEL", None)
    if pin is None:
        print("buttons: no board.NEOPIXEL, status LED disabled")
        return _NoPixel()
    try:
        from neopixel import NeoPixel
        return NeoPixel(pin, 1, brightness=0.2)
    except Exception as e:
        print("buttons: NeoPixel unavailable:", e)
        return _NoPixel()


def _make_button():
    pin = getattr(board, "BTN", None)
    if pin is None:
        print("buttons: no board.BTN, mode button disabled")
        return _NoButton()
    try:
        return digitalio.DigitalInOut(pin)
    except Exception as e:
        print("buttons: button unavailable:", e)
        return _NoButton()


pixel = _make_pixel()
button = _make_button()
