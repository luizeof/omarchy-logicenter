# AGENTS.md

Guidance for coding agents working on LogiCenter. Read this before changing
code. The long-form manual is in [`docs/`](docs/README.md).

## Project

LogiCenter is an independent Omarchy shell plugin (Quickshell/QML) plus a
Python HID++/Litra helper. It is a rebranded fork of
[MX Control](https://github.com/zachwilke/omarchy-mxcontrol) by Zach Wilke.

- Repository: <https://github.com/luizeof/omarchy-logicenter>
- Plugin id: `io.github.luizeof.logicenter`
- License: GPL-2.0-or-later
- Default branch: `main`
- Upstream credit must stay in `NOTICE`, `README.md`, and the sidebar.

The goal is a beautiful, keyboard-first control center for Logitech MX mice,
MX keyboards, the POP line, and Litra lights. It must feel native to Omarchy
and remain useful when a device, Solaar, or permission is missing.

## Hard rules

1. **Never remove upstream attribution.** Keep the original copyright and the
   MX Control credit.
2. **No arbitrary shell execution.** Actions use fixed whitelists
   (`OMARCHY_COMMANDS`, `LAUNCH_TARGETS`, menu routes). Do not add a free-form
   command field.
3. **No automatic sudo, install hooks, or symlinks.** Package installs and
   udev reloads are user-initiated through a visible terminal.
4. **Do not write to `/usr/share/omarchy`.** The plugin is self-contained.
5. **No telemetry, accounts, cloud sync, or network calls.**
6. **Hardware writes go through the helper.** QML must not open HID++ or
   `/dev/hidraw` directly.
7. **Keep the UI useful without hardware.** Test the no-device, no-Solaar, and
   read-only states.
8. **POP is not MX.** POP Icon (POP Icon Keys) is a POP keyboard with its own
   family, labels, and presets. Do not label it MX.
9. **Stable identity is `unitId`.** Do not key per-device state by Bluetooth
   MAC or hidraw path when `unitId` is available.
10. **Small, focused commits.** One behavior change per commit where practical.

## Architecture at a glance

```text
omarchy-shell (Quickshell)
├── BarWidget.qml        bar icon, tooltip, click routing
├── Panel.qml            summary popover
├── MxSettings.qml       settings window, Mouse/Keyboard/Lights workspaces
├── ActionEditor.qml     action form and presets
├── Service.qml          one shared service, helper lifecycle, status
├── Model.js             parsing, device families, labels, presets, layouts
├── I18n.js              EN / PT-BR / ES
├── mxctl.py             HID++ discovery, writes, memory, profiles
├── mxactions.py         action validation and execution
├── mxpointer.py         Hyprland pointer acceleration
└── lights.py            Litra USB HID driver
```

- `Service.qml` starts one `mxctl.py serve`. A lock prevents a second helper.
- The helper writes `$XDG_RUNTIME_DIR/logicenter/status.json`; the UI watches
  it. Commands go through `cmd-*.json` and are coalesced.
- User data lives in `~/.config/logicenter/`:
  `devices.json`, `profiles.json`, `actions.json`, `pointer.json`.
- `lights.py` is separate from the long-running helper.

Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full data flow.

## Where to change what

| Goal | File |
| --- | --- |
| Bar behavior | `BarWidget.qml` |
| Popover | `Panel.qml` |
| Settings UI / navigation | `MxSettings.qml` |
| Action editor | `ActionEditor.qml` |
| Service / process control | `Service.qml` |
| Device family, label, preset, key layout | `Model.js` |
| Translation | `I18n.js` |
| HID++ discovery / writes / store | `mxctl.py` |
| Action model / runtime | `mxactions.py` |
| Pointer acceleration | `mxpointer.py` |
| Litra protocol | `lights.py` |
| Litra permissions | `99-logicenter-litra.rules` |
| Plugin contract / version | `manifest.json` |

## Commands

```sh
# Full local checks
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
omarchy plugin validate .

# Helper smoke tests
python3 mxctl.py discover | python3 -m json.tool
python3 mxctl.py status | python3 -m json.tool
python3 lights.py list | python3 -m json.tool

# Reload the installed plugin
omarchy-shell shell reloadPlugins
```

Do not run destructive hardware tests. The suite uses synthetic packets and
mocks. If you test on real hardware, say which model and connection in the
commit/PR.

## Conventions

### QML

- Use `qs.Commons` / `qs.Ui` and theme tokens (`Commons.Color`, `Style`). Do not
  hardcode colors or pixel sizes.
- Always write `Commons.Color.*` (with `import qs.Commons as Commons`), never
  bare `Color.*`: Qt 6.12 (Omarchy 4.5 / 4.6+) adds a `QtQuick.Color` type that
  shadows it.
- Put user-visible strings in `I18n.js`.
- Keep the `window.width < Style.space(900)` compact layout usable.
- Use `Service` methods, not raw processes.
- Do not break passive fallback instances: they must not start a second idle
  poller.

### JavaScript

- `Model.js` and `I18n.js` are ES5-compatible and QML-loaded. No Node APIs, no
  imports, no modern syntax that QML's engine may not support.
- Keep functions pure and testable under Node.
- Use string IDs (`"195"`, `"416"`).
- Add a `test/settings_model.js` check for a new family, label, preset, or
  layout.

### Python

- Standard library plus Solaar's `logitech_receiver`.
- No `shell=True`. Build argument lists.
- Use the existing safe file helpers; treat stores as untrusted (bound size,
  reject symlinks, validate schema).
- Keep error messages actionable; they are shown in the UI.
- Do not block the UI forever on a device read.

## Testing requirements

Every behavior change needs a test where practical:

- HID++/store/action/pointer/Litra → a Python test.
- Labels, families, presets, parsing → `test/settings_model.js`.
- QML-only layout changes → the manual checklist in
  [docs/TESTING.md](docs/TESTING.md).

Before finishing:

- [ ] Python tests pass.
- [ ] Both Node checks pass.
- [ ] `omarchy plugin validate .` passes.
- [ ] The shell reloads without QML errors.
- [ ] No-device / read-only state still works.

## Git and release

- Commit style: `fix:`, `feat:`, `docs:`, `test:`, `chore:`.
- Keep `main` clean and push small commits.
- Bump `manifest.json` and `CHANGELOG.md` together for a release.
- Tag `vX.Y.Z`, push the tag, and publish GitHub release notes.
- Update the installed checkout and reload the shell.
- Full procedure: [docs/RELEASE.md](docs/RELEASE.md).
- Publishing rules: [docs/PUBLISHING.md](docs/PUBLISHING.md).

## Current scope and caveats

- Dynamic HID++ discovery means most MX devices work without a model
  allowlist; only labels/presets are model-aware.
- POP Icon is detected by name even when the HID `kind` is `unknown`.
- Litra driver and POP/MX keyboard controls may not have physical validation
  on every model. Be explicit about what was tested.
- The helper can briefly publish a read-only/MAC-only snapshot after a
  restart; it recovers within about 15 seconds.
- `divert-keys` and `change-host` are intentionally not restored from
  per-device memory.

## Skills

Repository skills live in `.codex/skills/`:

- `logicenter-dev` — orientation, commands, workflow.
- `logicenter-device-support` — families, labels, presets, matrices.
- `logicenter-actions` — action model, whitelists, runtime.
- `logicenter-litra` — Litra driver, protocol, permissions.
- `logicenter-ui` — QML, type workspaces, i18n.
- `logicenter-release` — validation, version, tag, publish.

Load the closest skill before a substantial change.

## Documentation

Start at [docs/README.md](docs/README.md). Key pages:

- [Architecture](docs/ARCHITECTURE.md)
- [Development](docs/DEVELOPMENT.md)
- [Actions](docs/ACTIONS.md)
- [Per-device memory](docs/PER-DEVICE-MEMORY.md)
- [Device matrix](docs/DEVICE-MATRIX.md)
- [Litra](docs/LITRA.md)
- [UI](docs/UI.md)
- [i18n](docs/I18N.md)
- [Testing](docs/TESTING.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Publishing](docs/PUBLISHING.md)
- [Release](docs/RELEASE.md)
- [FAQ](docs/FAQ.md)
- [Glossary](docs/GLOSSARY.md)

If code and docs disagree, fix both. The docs are part of the product.
