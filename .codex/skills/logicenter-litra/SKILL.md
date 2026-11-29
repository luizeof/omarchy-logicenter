---
name: logicenter-litra
description: Work on LogiCenter's internal Logitech Litra USB HID driver, its report protocol, discovery, permissions, Lights UI, or udev rules. Use when a Litra Glow/Beam/Beam LX is missing, denied, unresponsive, or when adding a new light model.
---

# Litra lights

Use this skill for `lights.py`, `99-logicenter-litra.rules`, and the Lights /
Setup UI.

## Key fact

Litra uses a separate USB HID protocol, **not HID++ and not Solaar**. The
driver speaks it directly through `/dev/hidraw*` using only the Python
standard library. There is no external `litra` CLI.

## Models

| Model | Product ID | Lumens |
| --- | --- | --- |
| Glow | `0xC900` | 20–250 |
| Beam | `0xC901`, `0xB901` | 30–400 |
| Beam LX | `0xC903` | 30–400 |

Vendor `0x046D`. Temperature `2700–6500 K` in 100 K steps. Beam LX uses HID
sub-command `0x06`; others use `0x04`.

## Protocol

20-byte report:

```text
[0]=0x11  [1]=0xFF  [2]=sub  [3]=command  [4..]=payload
```

| Command | Direction | Payload |
| --- | --- | --- |
| `0x01` | read | power (1 byte) |
| `0x1C` | write | power (1 byte) |
| `0x31` | read | brightness lumens (2, big-endian) |
| `0x4C` | write | brightness lumens (2) |
| `0x81` | read | temperature K (2) |
| `0x9C` | write | temperature K (2) |

Reads wait up to 1.5 s. A short/missing reply is an error, not a crash.

## CLI

```sh
python3 lights.py list
python3 lights.py rules-path
python3 lights.py set --id <id> --on
python3 lights.py set --id <id> --off
python3 lights.py set --id <id> --brightness-percent 60
python3 lights.py set --id <id> --temperature 4300
```

Validation: brightness 0–100, temperature a multiple of 100 in range, `--on`
and `--off` mutually exclusive, at least one change.

## Permissions

The bundled rule assigns Litra nodes to `video`, mode `0660`. Install:

```sh
sudo install -Dm644 99-logicenter-litra.rules /etc/udev/rules.d/99-logicenter-litra.rules
sudo usermod -aG video "$USER"
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Then reconnect the light; log out/in after a group change.

The UI's **Enable Litra access** runs the same steps in a visible terminal.
Never add silent sudo or an install hook.

## Adding a model

1. Find the product ID (`lsusb`, hidraw `uevent`).
2. Add `PRODUCTS[pid] = (type, name, min_lumens, max_lumens)`.
3. Use `beam_lx` only if sub-command `0x06` is needed.
4. Add the PID to the udev rule.
5. Add a report-layout test in `test/test_lights.py`.
6. Update `docs/LITRA.md`, `docs/DEVICE-MATRIX.md`, README.

## Debugging

```sh
lsusb | grep -i logitech
for f in /sys/class/hidraw/hidraw*/device/uevent; do grep -E "HID_NAME|HID_ID" "$f"; done
python3 lights.py list
```

- No node: USB/cable/port problem.
- Node but permission error: udev rule or group.
- Node, permission OK, no answer: firmware transition or another process
  holding the node; reconnect and retry.
- Never chmod `/dev/hidraw*` by hand; fix the rule.

## Tests

```sh
python3 -m unittest test.test_lights -v
```

Tests mock the handle and never touch hardware. State whether a real light was
tested.
