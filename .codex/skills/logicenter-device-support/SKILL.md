---
name: logicenter-device-support
description: Add or fix LogiCenter support for a Logitech mouse or keyboard model, including family detection, friendly control labels, presets, key layouts, device matrix, and regression tests. Use when a device is misclassified, appears under the wrong workspace, has unnamed controls, or when adding a new device family.
---

# Device support

Use this skill for model/family/label/preset work in `Model.js`, the device
matrix, and tests. Basic HID++ support is dynamic; most changes are labels and
presets, not a model allowlist.

## First inspect the real device

```sh
python3 mxctl.py discover | python3 -m json.tool
```

Record:

- `name`, `codename`, `productId`, `kind`
- `settings` names, especially `divert-keys` / `reprogrammable-keys`
- control IDs and their default labels
- whether the device is a mouse, keyboard, or unknown

If Solaar cannot open the device, the UI cannot show settings; fix permissions
first (`docs/TROUBLESHOOTING.md`).

## Classify the device

In `Model.js`:

- `isMouse(device)` — kind `mouse`/`trackball`/`touchpad`, or a mouse name.
- `isKeyboard(device)` — kind containing `key`, or a keyboard name.
- `keyboardFamily(device, setting)` — `full`, `s`, `mini`, or `pop`.
- `keyboardFamilyLabel(family, device)` — product display label.
- `mouseFamily(device)` / `mouseFamilyLabel` — `master`, `anywhere`,
  `vertical`, `lift`, `ergo`, or `pop`.

Important: **POP Icon (POP Icon Keys) is the POP family, not MX.** It must be
detected even when `kind` is `unknown`, and it must render in the Keyboard
workspace. Do not label it MX.

## Add labels and presets

1. Add a friendly label in `keyboardControlLabel` / `mouseControlLabel` or the
   `KEYBOARD_LABELS` / mouse label tables.
2. Add presets in `KEYBOARD_PRESETS` / mouse preset tables. Match the action
   modes used elsewhere (`shortcut`, `gesture`, `menu`, `command`, `launch`,
   `sequence`).
3. Keep labels model-aware only when the same CID means something different
   per model (for example control `416` on MX Master 4).
4. Do not invent a control the device does not expose. Presets are filtered by
   the reported controls.
5. Keep the generic path working: an unknown MX device should still get
   sensible labels.

## Key layouts

- F-row layouts live in `FROW_BY_FAMILY`.
- Keyboard layouts are built by `mxKeysLayoutFor(family, setting)`.
- Mouse layouts are built by `mxMouseLayoutFor(family, setting)`.
- A layout slot uses `slotCap` / `frowSlot` / `liveCap`.
- If a new key is added, put it in the layout and in the label/preset tables.

## Tests

Add checks in `test/settings_model.js` next to related fixtures:

```js
const device = { name: 'New Device', kind: 'keyboard', productId: 'XXXX' }
assert.equal(Model.isKeyboard(device), true)
assert.equal(Model.keyboardFamily(device, { keys: [] }), 's')
assert.equal(Model.controlLabel(device, { key: '264', label: 'Emoji' }), 'Emoji')
assert.deepEqual(Model.controlPresets(device, { key: '264' }).map(p => p.label), ['Emoji picker', 'Clipboard'])
```

Cover the fallback path too, not only the new model.

## Docs

Update:

- `docs/DEVICE-MATRIX.md` — model row, controls, special notes.
- `README.md` — supported-device table and POP/MX wording.
- `CHANGELOG.md` — user-facing fix/feature.

## Verify

```sh
node test/settings_model.js
python3 -m unittest discover -s test -v
omarchy plugin validate .
omarchy-shell shell reloadPlugins
```

Then check:

- The device appears in the correct type tab.
- The header shows the device's own name.
- Controls have friendly labels.
- Presets are relevant and do not reference missing controls.

State clearly in the commit/PR whether the model was physically tested.
