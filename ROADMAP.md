# LogiCenter roadmap

LogiCenter is built around dynamic HID++ discovery. New MX mice and keyboards
usually work as soon as Solaar can open them; labels and presets make them feel
native.

## Next

- **Logitech Litra lights** — power, brightness, and color temperature for
  Litra Glow / Beam / Beam LX. Litra is a separate USB HID protocol, so it will
  live in its own provider next to the HID++ device service. Hardware is needed
  to validate it; open an issue with your model and `lsusb` output.
- **Grouped device sections** — the device picker already groups mice,
  keyboards, and other devices. The next step is a dedicated **Lights** group
  and cards for each light.
- **More translations** — French, German, and Italian are welcome. The
  dictionaries live in [`I18n.js`](I18n.js).
- **Guided device profiles** — a small wizard that captures labels and presets
  for a new model and generates the `Model.js` entries and tests.
- **Migration from MX Control** — optional import of
  `~/.config/omarchy-mx/actions.json`, profiles, and pointer preferences.

## Non-goals

- Cloud accounts, Logi Options+ profiles, or telemetry.
- Arbitrary shell command execution from the action editor. Built-in actions
  and launchers are whitelisted.
- Editing files under `/usr/share/omarchy/`.

## How to help

1. Connect the device with Solaar installed.
2. Open **Buttons & actions** and note the controls that appear.
3. Add labels and presets in `Model.js`.
4. Add a regression check in `test/settings_model.js`.
5. Run `python3 -m unittest discover -s test`, `node test/settings_model.js`,
   and `omarchy plugin validate .`.
6. Open a pull request with a screenshot of the device page.
