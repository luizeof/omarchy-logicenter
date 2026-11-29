---
name: logicenter-dev
description: Orient a coding agent in the LogiCenter Omarchy plugin repository and run its edit/test/reload workflow. Use when starting any non-trivial change in this repo, when unsure which file owns a behavior, or when you need the validation commands.
---

# LogiCenter development workflow

Use this skill to get oriented before changing code.

## Read first

1. `AGENTS.md` — hard rules and project scope.
2. `docs/ARCHITECTURE.md` — process model and data flow.
3. The file that owns the behavior (see map below).

## Repository map

| Behavior | File |
| --- | --- |
| Bar icon / clicks | `BarWidget.qml` |
| Summary popover | `Panel.qml` |
| Settings window / type workspaces | `MxSettings.qml` |
| Action editor | `ActionEditor.qml` |
| Shared service / helper lifecycle | `Service.qml` |
| Families, labels, presets, layouts | `Model.js` |
| Translations | `I18n.js` |
| HID++ discovery/writes/memory/profiles | `mxctl.py` |
| Action validation/runtime | `mxactions.py` |
| Pointer acceleration | `mxpointer.py` |
| Litra | `lights.py` |
| Plugin contract/version | `manifest.json` |

## Standard loop

```sh
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
omarchy plugin validate .
omarchy-shell shell reloadPlugins
```

Helper-only checks:

```sh
python3 mxctl.py discover | python3 -m json.tool
python3 mxctl.py status | python3 -m json.tool
python3 lights.py list | python3 -m json.tool
```

## Rules that often matter

- QML never opens hardware; send `Service.writeCmd`.
- User-visible text goes in `I18n.js`.
- `Model.js` is ES5-compatible and Node-tested.
- POP is not MX. POP Icon is the POP family.
- Stable device identity is HID++ `unitId`.
- No arbitrary shell commands; use the whitelists.
- No automatic sudo, install hooks, or symlinks.
- Keep no-device and read-only states working.

## Before finishing

- Add a regression test for behavior changes.
- Update `CHANGELOG.md` and relevant docs.
- Run all checks above.
- Report what hardware, if any, was physically tested.

For deeper guidance: `docs/DEVELOPMENT.md`, `docs/TESTING.md`.
