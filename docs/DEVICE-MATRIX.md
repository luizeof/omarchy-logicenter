# Device and control matrix

Editions and regional bundles share the same HID++ control set unless the firmware differs. LogiCenter discovers controls from each device's HID++ `divert-keys` and
`reprogrammable-keys` settings. The CIDs below are the common values reported
by Logitech devices; firmware can expose a subset, add a control, or use a
different label. Anything the device reports is listed in the action editor.

## MX mice

| Model | Left / right | Middle | Back / forward | Gesture | SmartShift | DPI | Other |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MX Master | 80 / 81 (hardware remap only) | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel is a scroll axis |
| MX Master 2S | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel |
| MX Master 3 | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel |
| MX Master 3 for Business | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel |
| MX Master 3S | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel, quiet clicks |
| MX Master 3S for Business | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | Thumb wheel |
| MX Master 4 | 80 / 81 | 82 | 83 / 86 | 195 | 196 | — | **Actions Ring/haptic 416** |
| MX Anywhere 2 / 2S | 80 / 81 | 82 | 83 / 86 | — | 196 | — | Compact body |
| MX Anywhere 3 / 3S | 80 / 81 | 82 | 83 / 86 | — | 196 | — | Compact body |
| MX Anywhere 3 / 3S for Business | 80 / 81 | 82 | 83 / 86 | — | 196 | — | Compact body |
| MX Vertical | 80 / 81 | 82 | 83 / 86 | — | — | 237 / 253 | Vertical grip |
| MX Ergo / Ergo S | 80 / 81 | 82 | 83 / 86 | — | — | 237 / 253 | Trackball |
| MX Lift | 80 / 81 | 82 | 83 / 86 | — | — | 237 / 253 | Vertical grip |
| POP Mouse | 80 / 81 | 82 | 83 / 86 | 195 | — | — | Emoji 264 |

**Software actions** are available for controls the device marks divertable:
middle, back, forward, gesture, SmartShift, DPI, Actions Ring, and POP emoji.
Left and right click are hardware-remap only, because diverting them would break
normal clicking. The thumb wheel is a scroll axis, not a button.

## MX keyboards

| Model | F-row | Custom keys | Easy Switch | Backlight |
| --- | --- | --- | --- | --- |
| MX Keys | Brightness, task view, media | Dictation 259, Emoji 264, Capture 266, Mic mute 284, AI 436 | 209–211 | 226 / 227 or setting |
| MX Keys S | Brightness, task view, media | Dictation 259, Emoji 264, Capture 266, Mic mute 284, AI 436, DND 285 | 209–211 | Setting |
| MX Keys for Business | Brightness, task view, media | Dictation 259, Emoji 264, Capture 266, Mic mute 284 | 209–211 | Setting |
| MX Keys S for Business | Brightness, task view, media | Dictation 259, Emoji 264, Capture 266, Mic mute 284, AI 436 | 209–211 | Setting |
| MX Keys Mini for Mac | Compact row | Dictation 259, Emoji 264, Capture 266, Mic mute 284 | 209–211 | Setting |
| MX Keys Mini | Compact row | Dictation 259, Emoji 264, Capture 266, Mic mute 284, DND 285 | 209–211 | Setting |
| MX Keys Mini for Business | Compact row | Dictation 259, Emoji 264, Capture 266, Mic mute 284 | 209–211 | Setting |
| MX Keys for Mac | Brightness, media, language | Dictation 259, Emoji 264, Capture 266, Mic mute 284 | 209–211 | Setting |
| MX Mechanical | Full row | Media, backlight, dictation/emoji where reported | 209–211 | Setting |
| MX Mechanical Mini | Compact row | Media, backlight, dictation/emoji where reported | 209–211 | Setting |
| MX Mechanical Mini for Mac / Business | Compact row | Media, backlight, dictation/emoji where reported | 209–211 | Setting |
| Craft | Full row + crown | Media, dictation/emoji where reported | 209–211 | Setting |
| POP Keys | Compact row | Emoji 260–263, 419–422; Emoji 264; Dictation 259; Capture 266; Mic mute 284; Cut/Copy/Paste 425–427 | 209–211 | — |
| POP Icon / POP Icon Keys | Compact row | Emoji variants, Dictation, Capture, Mic mute, Cut/Copy/Paste | 209–211 | — |

Key IDs:

| Key | CID | Presets |
| --- | --- | --- |
| Dictation | 259 | `omarchy dictation toggle`, Clipboard |
| Emoji / POP emoji | 260–264, 419–422 | Emoji picker, Clipboard |
| Screen capture | 266 | Screenshot region, OCR |
| Mic mute | 284 | Do not disturb, Lock |
| Do not disturb | 285 | Do not disturb, Lock |
| Cut / Copy / Paste | 425 / 426 / 427 | `CTRL+x`, `CTRL+c`, `CTRL+v`, Clipboard |
| AI | 436 | Omarchy menu, Clipboard |
| Context menu | 234 | Omarchy menu, Clipboard |
| Lock | 111 | Lock, Do not disturb |
| Print Screen | 191 | Screenshot region, OCR |
| Easy Switch | 209–211 | Any command |
| Play/Pause | 321 | Any command |
| Right Option | 316 | Any command |
| Calculator | 10 | Any command |

## Logitech Litra lights

| Model | USB product ID | Controls |
| --- | --- | --- |
| Litra Glow | `0xC900` | Power, brightness, temperature |
| Litra Beam | `0xC901` / `0xB901` | Power, brightness, temperature |
| Litra Beam LX | `0xC903` | Power, brightness, temperature; rear RGB is detected by the protocol but not exposed in the first Lights UI |

Litra is a separate USB HID protocol, not HID++. LogiCenter speaks it directly
through `/dev/hidraw*`; no external CLI is used. The bundled
`99-logicenter-litra.rules` gives the `video` group access.

## What is not a button

- Left and right click on any mouse (hardware remap only).
- Thumb/side wheel on MX Master, Anywhere, and POP (scroll axis).
- Crown rotation on Craft (a dial, not a discrete key).
- Litra brightness/temperature (analog values, not keys).

## Stable identity and per-device memory

LogiCenter keys saved settings by the HID++ `unitId` (falling back to serial
and then path). This survives Bluetooth reconnects better than the MAC address
that Solaar sometimes exposes as `serial`. Per-device settings are stored in
`~/.config/logicenter/devices.json` and restored when the device is opened or
reconnects. Actions, profiles, and pointer acceleration are stored separately,
also per device.

## Adding a model

1. Connect it with Solaar installed.
2. Open **Controls & shortcuts** / **Keys & shortcuts** and note the controls
   the device reports.
3. Add a label or preset in `Model.js` if the Solaar name is unclear.
4. Add a regression check in `test/settings_model.js`.
5. Run the tests and open a pull request with a screenshot.

There is no model allowlist for basic use; only labels and presets are
model-aware.
