# Litra lights

LogiCenter controls Logitech Litra Glow, Litra Beam, and Litra Beam LX lights
through their own USB HID protocol. It does not use the external `litra` CLI,
does not use Solaar, and does not require a background daemon.

The driver is `lights.py`. The UI is the **Lights** workspace and the Litra
card on the **Setup** page.

## Supported models

| Model | USB product ID | Brightness range | Notes |
| --- | --- | --- | --- |
| Litra Glow | `0xC900` | 20–250 lm | Compact streaming light |
| Litra Beam | `0xC901` / `0xB901` | 30–400 lm | Desktop light |
| Litra Beam LX | `0xC903` | 30–400 lm | Rear RGB is detected but not exposed yet |

Vendor ID: `0x046D` (Logitech).

Color temperature is `2700–6500 K` in 100 K steps. Brightness is exposed as a
percentage in the UI and converted to the model's lumen range by the driver.

## Why a separate driver

Litra uses a small USB HID report protocol that is separate from HID++. Solaar
does not manage Litra lights, and the upstream `litra` command-line tool is an
extra dependency. LogiCenter speaks the protocol directly through
`/dev/hidraw*` with only the Python standard library.

The report layout follows the open-source
[litra-rs](https://github.com/timrogers/litra-rs) project (MIT) by Tim Rogers.

## Protocol summary

A 20-byte output report:

| Offset | Value | Meaning |
| --- | --- | --- |
| `0` | `0x11` | Report ID |
| `1` | `0xFF` | Destination |
| `2` | `0x04` or `0x06` | Sub-command (`0x06` for Beam LX, `0x04` otherwise) |
| `3` | command | See below |
| `4…` | payload | Big-endian values |

Commands used:

| Command | Direction | Meaning |
| --- | --- | --- |
| `0x01` | Read | Power state (1 byte) |
| `0x1C` | Write | Power on/off (1 byte) |
| `0x31` | Read | Brightness in lumens (2 bytes) |
| `0x4C` | Write | Brightness in lumens (2 bytes) |
| `0x81` | Read | Color temperature in Kelvin (2 bytes) |
| `0x9C` | Write | Color temperature in Kelvin (2 bytes) |

Reads wait up to 1.5 seconds for a response. A short or missing response is
reported as a device error, not a crash.

## Discovery

`lights.py list` scans `/sys/class/hidraw/hidraw*`, reads each
`device/uevent`, and keeps nodes whose `HID_ID` vendor is `046D` and product is
one of the IDs above.

For each light it reports:

| Field | Meaning |
| --- | --- |
| `id` | `HID_UNIQ` serial, or the hidraw node name |
| `name` | Model name |
| `type` | `glow`, `beam`, or `beam_lx` |
| `serial` | `HID_UNIQ` if present |
| `path` | `/dev/hidrawN` |
| `on` | Current power state |
| `brightness` | Current lumens |
| `minBrightness`, `maxBrightness` | Model range |
| `temperature`, `minTemperature`, `maxTemperature` | Current and allowed Kelvin |
| `hasBack` | `true` for Beam LX |
| `accessible` | Whether the node could be opened |
| `error` | Device-specific error, if any |

`list_lights()` returns `ok: true` even when no light is connected. A missing
light is not a permission error.

## CLI

The driver is intentionally small and scriptable:

```sh
python3 lights.py list
python3 lights.py rules-path
python3 lights.py set --id <id> --on
python3 lights.py set --id <id> --off
python3 lights.py set --id <id> --brightness-percent 60
python3 lights.py set --id <id> --temperature 4300
```

`set` accepts any combination of `--on`/`--off`, `--brightness-percent`, and
`--temperature`. It writes only the requested properties and returns the list
of changes:

```json
{"ok": true, "id": "ABC123", "changed": ["on", "brightness"]}
```

Validation:

- Brightness percentage must be `0–100`.
- Temperature must be a multiple of 100 within the model range.
- `--on` and `--off` are mutually exclusive.
- At least one change is required.

Errors are JSON with `ok: false` and a human-readable `error`.

## Permissions

`/dev/hidraw*` is normally root-only. The bundled
[`99-logicenter-litra.rules`](../99-logicenter-litra.rules) assigns Litra
nodes to the `video` group with mode `0660`:

```udev
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c900", GROUP="video", MODE="0660"
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c901", GROUP="video", MODE="0660"
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="b901", GROUP="video", MODE="0660"
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c903", GROUP="video", MODE="0660"
```

Install it manually:

```sh
sudo install -Dm644 99-logicenter-litra.rules /etc/udev/rules.d/99-logicenter-litra.rules
sudo usermod -aG video "$USER"
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Then reconnect the light. If you were just added to `video`, log out and back
in so the new group membership applies.

The **Setup** page offers **Enable Litra access**. It opens a visible terminal
with the same commands; there is no silent sudo and no install hook. The
button is optional: advanced users can install the rule themselves.

## UI behavior

- **Lights** workspace lists every connected Litra with power, brightness, and
  temperature.
- The page explains when a light is found but access is denied.
- The page explains when no light is connected.
- Changes are applied immediately; the page re-lists after a write.
- The Lights tab is independent of the mouse/keyboard device picker.

## Limitations

- Beam LX rear RGB is detected (`hasBack`) but not exposed in the first UI.
- Some older Glow firmware ignores brightness/temperature queries while the
  light is transitioning. The driver keeps the last known values instead of
  failing discovery.
- The driver does not persist light state across a power cycle. Litra
  firmware owns that behavior.
- Only USB-connected lights are supported. Bluetooth Litra models are not part
  of this protocol.

## Tests

`test/test_lights.py` covers:

- Report layout for Glow and Beam LX.
- `HID_ID` parsing.
- Sysfs discovery.
- Power/brightness/temperature probing.
- Permission denied handling.
- Power, brightness, and temperature writes.
- Invalid values.

Run:

```sh
python3 -m unittest test.test_lights -v
```

The tests mock `/dev/hidraw` and never touch a physical light.

## Adding a model

1. Find the product ID with `lsusb` or the hidraw `uevent`.
2. Add it to `PRODUCTS` with `(type, name, min_lumens, max_lumens)`.
3. Use `beam_lx` only if the model needs sub-command `0x06`.
4. Add the product ID to `99-logicenter-litra.rules`.
5. Add a report-layout test.
6. Update this page, `docs/DEVICE-MATRIX.md`, and the README.
7. Test on hardware if possible; otherwise state that it is unverified.
