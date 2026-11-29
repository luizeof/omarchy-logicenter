# Testing

LogiCenter uses three test layers:

1. Python unit tests for the helper, protocol, stores, actions, pointer
   runtime, and Litra.
2. Node checks for `Model.js` and `I18n.js`.
3. Manual UI and hardware checks.

No automated test changes connected hardware. HID++ packets, Hyprland IPC,
Solaar handles, and `/dev/hidraw` are mocked.

## Quick run

```sh
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
omarchy plugin validate .
```

CI runs the same Python and Node checks on every push to `main` and every pull
request. See `.github/workflows/test.yml`.

## Python test map

| File | Covers |
| --- | --- |
| `test/test_actions.py` | Binding validation, gestures, menus, commands, launchers, sequences, packet parsing, focus pinning, diversion, listener lifecycle, IPC, profiles |
| `test/test_device_store.py` | Stable identity, save/load, alias migration, restore, skip rules |
| `test/test_lights.py` | Litra report layout, discovery, probing, permissions, writes, validation |
| `test/test_pointer.py` | Acceleration curve, naming, Hyprland IPC, event socket, store/profile, UI contract |
| `test/test_performance.py` | QML model calls, status pipeline, idle polling, helper event loop, write deduplication, command draining |
| `test/test_plain_hid_text.py` | HTML escaping, status recovery |
| `test/test_runtime_dir.py` | Runtime directory selection and permissions |

Run one file:

```sh
python3 -m unittest test.test_actions -v
python3 -m unittest test.test_device_store -v
python3 -m unittest test.test_lights -v
```

Run one test:

```sh
python3 -m unittest test.test_actions.AssignmentTests.test_override_requires_default_and_falls_back -v
```

## JavaScript test map

### `test/settings_model.js`

Loads `Model.js` and `I18n.js` with Node and checks:

- Control discovery from `divert-keys` and `reprogrammable-keys`.
- Friendly labels for MX Master 3/3S/4, MX Keys S, MX Anywhere, MX Ergo, POP
  Keys, POP Icon, POP Mouse.
- Presets per control and model.
- Keyboard and mouse family detection, including POP Icon by name.
- Action summaries and step text.
- Status parsing, pointer patches, profile acceleration.
- Device grouping.
- Translation fallback and language count.

### `test/plain_hid_text.js`

Checks the HID text sanitizer with ampersands, angle brackets, and malformed
input.

### `test/service_recovery.py`

A helper script used by the Python performance/recovery tests to simulate a
service restart. It is not a standalone test module.

## What is mocked

| Real dependency | Mock |
| --- | --- |
| Solaar `logitech_receiver` | Fake handles, settings, and packets |
| `/dev/hidraw` | `FakeHandle` with scripted responses |
| Hyprland IPC | `FakeHyprland` and `FakeEvents` |
| `omarchy` CLI | Recorded subprocess calls |
| Filesystem stores | Temporary directories |
| Time | Short waits and deterministic thresholds where possible |

If a test needs a real device, it belongs in the manual checklist, not in the
suite.

## Writing a Python test

- Use `unittest`, not pytest.
- Put fixtures in the test file or a small helper; do not depend on the
  developer's home directory.
- Use `tempfile.TemporaryDirectory()` for stores.
- Assert both the success path and the validation/error path.
- Keep hardware packets synthetic.
- Prefer behavior assertions over implementation details.
- Bound waits; a hanging test is a bug.

## Writing a JavaScript check

`Model.js` is QML-compatible ES5. The Node harness uses `require`, but the
module must not use Node APIs.

- Add `assert.equal` / `assert.deepEqual` near the related fixture.
- Use a realistic device object (`name`, `kind`, `productId`, `settings`).
- Cover the fallback path, not only the new model.
- Keep the script deterministic and dependency-free.

## Manual UI checklist

Run after a QML change:

- [ ] Plugin reloads with no QML errors.
- [ ] Bar icon renders in the current theme.
- [ ] Left click opens the summary.
- [ ] Right click opens settings on the selected device.
- [ ] Middle click refreshes.
- [ ] Mouse tab shows only mice; Keyboard tab shows only keyboards.
- [ ] Lights tab shows Litra or a clear empty state.
- [ ] Compact layout at 560 px is usable.
- [ ] `Ctrl+1…9`, `Ctrl+R`, and `Escape` work.
- [ ] Sidebar Close hides the window.
- [ ] No titlebar when the recommended Hyprland rule is active.
- [ ] Language switch updates labels.
- [ ] Read-only state appears without Solaar or permission.
- [ ] No device state does not crash.
- [ ] Long device names do not overflow.

## Manual hardware checklist

Run before a release that touches HID++:

- [ ] Device appears in the correct type tab.
- [ ] Battery and connection are correct.
- [ ] A setting write persists after closing and reopening.
- [ ] The setting restores after disconnect/reconnect.
- [ ] An action fires and the button still clicks normally after removal.
- [ ] A gesture click does not fire the gesture by accident.
- [ ] Easy Switch host names persist.
- [ ] Litra power, brightness, and temperature work (if available).
- [ ] Helper exit restores every diverted control.

State clearly in the PR which hardware was tested and which was not.

## CI

`.github/workflows/test.yml`:

- Ubuntu latest.
- Python 3.12.
- Node 20.
- `python3 -m unittest discover -s test -v`.
- `node test/plain_hid_text.js`.
- `node test/settings_model.js`.

`omarchy plugin validate` is run locally because it needs the Omarchy CLI.
Run it before every push that changes `manifest.json` or the plugin layout.

## Performance checks

`test/test_performance.py` protects the design:

- The idle UI does not spam `discover`.
- The helper is event-driven, not a busy loop.
- Identical status payloads are not rewritten.
- The command spool drains in order.
- QML model helpers referenced by the UI exist.
- Kernel power-supply reads are used before HID++ battery.

If you change the helper loop or the service lifecycle, run this file first.

## Troubleshooting tests

| Symptom | Fix |
| --- | --- |
| `ModuleNotFoundError: logitech_receiver` | Tests should not import Solaar directly; check the test's import guard |
| Permission error on `/dev/hidraw` | A test is touching real hardware; mock it |
| Node `Cannot find module` | Run from the repository root |
| QML test fails after a rename | Update `test/performance` references and `Model.js` exports |
| `omarchy plugin validate` fails | Check `manifest.json`, entry points, and symlinks |

See [DEVELOPMENT.md](DEVELOPMENT.md) for the reload loop and
[TROUBLESHOOTING.md](TROUBLESHOOTING.md) for runtime issues.
