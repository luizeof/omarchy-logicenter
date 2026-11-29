---
name: logicenter-ui
description: Change LogiCenter's QML UI, Mouse/Keyboard/Lights type workspaces, sidebar navigation, bar/popover interaction, or translations. Use when editing MxSettings.qml, Panel.qml, BarWidget.qml, ActionEditor.qml, I18n.js, or fixing a layout/theme/i18n issue.
---

# UI and i18n

Use this skill for QML and translation work.

## Surfaces

| File | Surface |
| --- | --- |
| `BarWidget.qml` | Bar icon, tooltip, click routing |
| `Panel.qml` | Summary popover |
| `MxSettings.qml` | Full settings window |
| `ActionEditor.qml` | Action form |
| `MxIcon.qml` | Themed icon |

## Interaction contract

- Left click bar: toggle summary.
- Right click bar: open full settings, keep selected device.
- Middle click bar: live refresh.
- Hover bar: warm up the helper.
- Sidebar **Close**: hide the window.
- `Escape`: close.
- `Ctrl+1…9`: jump to sidebar page.
- `Ctrl+R`: live refresh.

Do not add a second helper or a second shell.

## Type workspaces

`deviceType` is `mouse`, `keyboard`, or `lights`.

- Mouse shows only `Model.isMouse` devices and mouse pages.
- Keyboard shows only `Model.isKeyboard` devices and keyboard pages.
- Lights shows Litra and no device picker.
- The compact layout (`window.width < Style.space(900)`) uses the same
  three-way selector.

Important: POP Icon is a **keyboard**, not MX and not “Other”.

## Rules

- Use `qs.Commons` / `qs.Ui` and theme tokens. No hardcoded colors or sizes.
- All user-visible strings go through `I18n.t(lang, key)`.
- Use `Model.js` for formatting, bounds, labels, and summaries.
- Writes go through `Service.writeCmd`; never start a hardware process in QML.
- Preserve empty, read-only, offline, and progress states.
- Do not break passive fallback `Service` instances.
- Keep the compact layout usable at 560 px.
- Escape HID text before display (use `Model.plainHidText`/existing helpers).

## Adding a string

1. Add `"group.key": "English"` to `STRINGS.en`.
2. Add `pt-BR` and `es` translations.
3. Use `I18n.t(lang, "group.key")`.
4. Run `node test/settings_model.js`.

A partial translation falls back to English. Device names and HID setting
names are not translated. POP/MX product labels stay in English.

## Adding a row/card

1. Put it in the correct page and type in `MxSettings.qml`.
2. Add the string to `I18n.js`.
3. Use a `Model.js` helper for bounds/formatting.
4. Send a `set` command through the service.
5. Check wide and compact layouts, no-device, and read-only states.
6. Reload and look for QML warnings.

## Tests and verification

```sh
node test/settings_model.js
node test/plain_hid_text.js
python3 -m unittest discover -s test -v
omarchy plugin validate .
omarchy-shell shell reloadPlugins
```

Manual checklist: `docs/TESTING.md`. UI details: `docs/UI.md`. i18n details:
`docs/I18N.md`.
