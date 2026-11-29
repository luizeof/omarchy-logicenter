---
name: logicenter-actions
description: Change the LogiCenter action model, editor, whitelisted Omarchy commands/launchers, gesture behavior, or action runtime. Use when adding an action mode or command, debugging a button that does not fire, or touching mxactions.py or ActionEditor.qml.
---

# Actions and runtime

Use this skill for anything involving button/key assignments.

## Data model

`mxactions.py` owns validation and execution. `ActionEditor.qml` owns the form.
`Model.js` owns summaries and presets.

A binding:

```json
{
  "device": "unitId",
  "control": "195",
  "app": "",
  "mode": "shortcut",
  "shortcut": "CTRL+c",
  "gestures": {}
}
```

Modes: `shortcut`, `gesture`, `menu`, `command`, `launch`, `sequence`.

Rules:

- One `All apps` (`app: ""`) row per control is required before an override.
- Max 128 bindings, max 16 steps.
- A gesture direction is independent; an empty direction does nothing.
- A click in non-gesture mode is a normal press; movement is ignored.
- Only gesture mode uses movement.

## Adding a whitelisted command or launcher

In `mxactions.py`:

```python
OMARCHY_COMMANDS = {
    "new-command": (["toggle", "thing"], "Label"),
}
```

or:

```python
LAUNCH_TARGETS = {
    "new-app": (["launch", "new-app"], "New app"),
}
```

Rules:

- The value is an argument list, never a shell string.
- No `shell=True`.
- Verify the `omarchy` subcommand exists on the supported Omarchy release.
- Add a test in `test/test_actions.py`.
- Update `docs/ACTIONS.md` and the README list.
- Keep the label user-facing and short.

Menu routes are `root`, `system`, `theme`, `keybindings`, `region`, `about`
plus a pattern-validated custom submenu id.

## Runtime behavior to preserve

- Independent HID++ read handle for notifications.
- Divert only while a binding exists; restore on removal/disconnect/exit.
- Click fires on release so gestures can win.
- Movement threshold prevents jitter from becoming a swipe.
- Shortcut steps pin the focused window and abort if focus changes.
- App override lookup falls back to `All apps`.
- A failed action reports an error without killing the listener.
- Never take over a diversion already owned by a Solaar rule.

## Debugging a dead button

1. Confirm the control appears in the editor.
2. Confirm the device is writable.
3. Remove and re-save the assignment.
4. Check `actionRuntime.error` in `status.json`.
5. Check Solaar rule handling; it must be **Regular** for LogiCenter to divert.
6. Reconnect the device if a crash left it diverted.

## Tests

```sh
python3 -m unittest test.test_actions -v
node test/settings_model.js
```

Cover: validation, override fallback, gestures, each mode, click-on-release,
threshold, focus pinning, error handling, restore, and whitelists.

## Docs

Update `docs/ACTIONS.md`, `docs/DEVICE-MATRIX.md` if controls change, and
`CHANGELOG.md`. Keep the README action list in sync.
