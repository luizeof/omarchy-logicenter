# LogiCenter documentation

This folder is the long-form manual for LogiCenter. The top-level
[README](../README.md) is the quick start; these documents explain how the
plugin works, how to change it, and how to ship it.

## Start here

| Document | Read it when |
| --- | --- |
| [Architecture](ARCHITECTURE.md) | You need the process model, data flow, files, and component map. |
| [Development](DEVELOPMENT.md) | You are setting up the repo, running the plugin, or debugging locally. |
| [Actions](ACTIONS.md) | You are changing the action model, presets, commands, launchers, or sequences. |
| [Per-device memory](PER-DEVICE-MEMORY.md) | You are changing persistence, stable IDs, or reconnect behavior. |
| [Device matrix](DEVICE-MATRIX.md) | You need to know which controls a model exposes and what is mappable. |
| [Litra](LITRA.md) | You are touching the USB HID light driver or its udev rules. |
| [UI](UI.md) | You are changing the sidebar, type workspaces, bar popover, or window rules. |
| [i18n](I18N.md) | You are adding or changing translations. |
| [Testing](TESTING.md) | You are adding tests or reviewing CI coverage. |
| [Troubleshooting](TROUBLESHOOTING.md) | A device, action, light, or permission is not behaving. |
| [Publishing](PUBLISHING.md) | You are validating the plugin against Omarchy or listing it in the marketplace. |
| [Release](RELEASE.md) | You are bumping the version, tagging, and publishing a release. |
| [FAQ](FAQ.md) | A short answer is enough. |
| [Glossary](GLOSSARY.md) | HID++, CID, diversion, unitId, and other terms. |

## Repository map

```text
.
├── manifest.json          plugin contract and bar widget schema
├── BarWidget.qml          bar icon, tooltip, click behavior
├── Panel.qml              summary popover
├── MxSettings.qml         full settings window (type workspaces)
├── ActionEditor.qml       action trigger editor and presets
├── Service.qml            one shared service for the whole shell
├── Model.js               status parsing, device families, presets
├── I18n.js                English, Portuguese (Brazil), Spanish
├── mxctl.py               HID++ helper, command spool, status, memory
├── mxactions.py           action runtime and step executor
├── mxpointer.py           per-device pointer acceleration
├── lights.py              internal Logitech Litra USB HID driver
├── 99-logicenter-litra.rules  udev access for Litra
├── icons/                 app icon (SVG + PNG)
├── docs/                  this manual
├── test/                  Python and JavaScript tests
└── .codex/skills/         agent skills for this repository
```

## Conventions used in the docs

- Paths starting with `~` are relative to the user's home directory.
- `$XDG_RUNTIME_DIR` is the session runtime directory (usually
  `/run/user/<uid>`).
- “HID++” is Logitech's proprietary protocol; “Litra” is a separate USB HID
  protocol.
- “Trigger” means a mouse button or keyboard key that can be assigned an action.
- “Action” is what happens when the trigger fires: a shortcut, menu toggle,
  command, launcher, or sequence.
