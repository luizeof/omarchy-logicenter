<img src="icons/logicenter.svg" width="88" alt="LogiCenter">

# LogiCenter

**A beautiful, keyboard-first control center for Logitech MX mice and keyboards on [Omarchy](https://omarchy.org/).**

LogiCenter brings battery, pointer, scroll, button, key, profile, and automation controls into one place. It runs as a native Omarchy shell plugin (Quickshell), so it follows your theme, opens from the bar, and never starts a second shell.

> Independent community project. Not affiliated with or endorsed by Logitech.

![LogiCenter settings window](docs/settings-point-scroll.png)

## Why LogiCenter

Logitech's desktop software does not exist on Linux. Solaar exposes the HID++ protocol, but its interface is built for debugging settings, not for daily use. LogiCenter turns that foundation into a focused desktop experience:

- **One deck for every MX device** — mice, keyboards, and future models through the same dynamic HID++ discovery.
- **Beautiful by default** — theme-aware surfaces, an icon sidebar, clear cards, and no raw protocol noise.
- **Keyboard-first** — every section is reachable from the keyboard (`Ctrl+1` … `Ctrl+9`), and the whole app follows Omarchy's focus and motion language.
- **Actions, not just settings** — open the Omarchy menu, run built-in commands, launch apps, send shortcuts, or chain a mixed sequence.
- **Truly local** — profiles, actions, pointer preferences, and per-device memories stay on your computer. No account, no cloud, no telemetry.
- **Mouse, Keyboard, Lights** — separate workspaces for each device type, so a mouse never shows keyboard-only rows and a keyboard never shows pointer settings.

See [docs/DEVICE-MATRIX.md](docs/DEVICE-MATRIX.md) for every MX mouse and keyboard family, the known control IDs, and what is software-mappable. The full manual — architecture, development, actions, per-device memory, Litra, UI, i18n, testing, publishing, and troubleshooting — starts at [docs/README.md](docs/README.md). See [ROADMAP.md](ROADMAP.md) for new device profiles and translations. Release notes live in [CHANGELOG.md](CHANGELOG.md).

## Screenshots

| Cursor & wheel | Lights |
| --- | --- |
| ![Settings window](docs/settings-point-scroll.png) | ![Lights](docs/settings-lights.png) |

| Setup | Language, credits, and Close |
| --- | --- |
| ![Setup](docs/settings-setup.png) | ![Sidebar](docs/settings-sidebar.png) |

## Supported devices

LogiCenter asks each device which HID++ controls it exposes. It is not limited to a hardcoded model list, so new MX devices usually appear as soon as Solaar can open them.

| Family | Examples | What works |
| --- | --- | --- |
| **MX Master mice** | MX Master 3, 3S, 4 | Battery, DPI, SmartShift, scroll, thumb wheel, button actions, gestures, profiles |
| **MX Keys keyboards** | MX Keys, MX Keys S, MX Keys Mini, MX Keys for Business | Battery, Fn swap, backlight, key actions, profiles |
| **MX Mechanical** | MX Mechanical, MX Mechanical Mini | Battery, backlight, key actions, profiles |
| **Craft** | Craft Advanced Keyboard | Battery, backlight, crown/key settings as reported |
| **POP line** | POP Keys, POP Icon (POP Icon Keys), POP Mouse | Dynamic HID++ controls, keyboard labels/presets, and a POP mouse layout |
| **Future MX devices** | — | Dynamic discovery; add labels and presets in `Model.js` when a new control appears |
| **Logitech Litra lights** | Glow, Beam, Beam LX | Power, brightness, and color temperature through the built-in USB HID driver |

POP Keys, POP Icon, and POP Mouse are detected by name. Their HID++ controls appear automatically; the editor adds labels and presets for emoji, dictation, capture, mic mute, AI, context-menu, lock, and print-screen keys.

**MX Master 4 note:** the new haptic / Actions Ring button is exposed as control `416` and is labeled **Actions Ring (Haptic)**. Assign it the Omarchy menu, a built-in command, an app, or a sequence.

### Per-device memory

LogiCenter remembers the last value of every hardware setting, per device, in `~/.config/logicenter/devices.json`. The key is the stable HID++ `unitId`, not the Bluetooth MAC, so a disconnect/reconnect does not orphan the settings. When a device opens or reconnects, the helper reapplies its stored values before publishing the snapshot.

This is separate from **Setups**: a setup is a named snapshot you apply manually; the per-device memory is the automatic “put it back the way I left it” layer. Actions, pointer acceleration, and setups are also keyed per device.

### Custom keys on MX and POP keyboards

LogiCenter exposes the keyboard's custom HID++ keys as triggers, the same way it exposes the MX Master buttons. The editor labels them and offers quick presets:

| Key | CID | Presets / behavior |
| --- | --- | --- |
| Emoji and POP emoji keys | `260`–`264`, `419`–`422` | Emoji picker, Clipboard |
| Dictation | `259` | `omarchy dictation toggle`, Clipboard |
| Screen capture | `266` | Screenshot region, OCR |
| Mic mute | `284` | Do not disturb, Lock |
| Do not disturb | `285` | Do not disturb, Lock |
| Cut / Copy / Paste | `425` / `426` / `427` | `CTRL+x`, `CTRL+c`, `CTRL+v`, Clipboard |
| AI key | `436` | Omarchy menu, Clipboard |
| Context menu | `234` | Omarchy menu, Clipboard |
| Lock | `111` | Lock, Do not disturb |
| Print Screen | `191` | Screenshot region, OCR |
| Host 1–3 | `209`–`211` | Shown as Easy Switch keys; assign any command |

MX Master 3/3S buttons are first-class triggers too: middle, back, forward, gesture, and SmartShift all appear in the editor with presets, just like the MX Master 4 Actions Ring. There is no model allowlist; the controls come from the device's `divert-keys` list.

### Logitech Litra lights

Litra Glow, Beam, and Beam LX use a separate USB HID protocol, so they are not discovered through Solaar. LogiCenter speaks that protocol directly — there is no external `litra` CLI or binary to install.

`/dev/hidraw*` is root-only by default. Open **Settings → Setup** (or **Lights**) and click **Enable Litra access**, or install the bundled [`99-logicenter-litra.rules`](99-logicenter-litra.rules) manually:

```sh
sudo install -Dm644 99-logicenter-litra.rules /etc/udev/rules.d/99-logicenter-litra.rules
sudo usermod -aG video "$USER"
sudo udevadm control --reload-rules && sudo udevadm trigger
```

Reconnect the light and log out/in if you were added to the video group. Then open **Settings → Lights**: LogiCenter lists connected Litra devices and exposes power, brightness, and temperature. The page explains what is missing when access is denied.

### What is and is not a button

On MX Master 3/3S/4:

| Control | Software action? | Notes |
| --- | --- | --- |
| Left / right click | No | Hardware remap only; diverting would break normal clicking |
| Middle / scroll click | Yes | Usually a middle click |
| Back / forward | Yes | Great for navigation or app actions |
| Gesture button | Yes | Click plus up/down/left/right gestures |
| SmartShift button | Yes | Taking it over stops the hardware ratchet toggle |
| Actions Ring / haptic (MX 4) | Yes | Control `416`; click plus gestures |
| Thumb wheel | No | A scroll axis, not a button; invert and HID++ mode are configurable |

## Security and Omarchy plugin rules

Omarchy plugins run as unsandboxed code inside the long-lived `omarchy-shell` process, with the permissions of your user account. Only add repositories you trust, and read the code before enabling.

LogiCenter follows the Omarchy third-party plugin contract:

- `schemaVersion: 1` manifest with `id`, `name`, `version`, `kinds`, and `entryPoints`
- Public GPL-2.0-or-later source and a README
- `omarchy plugin validate .` passes
- No symlinks, no install hooks, no writes to `/usr/share/omarchy`
- No automatic sudo; the optional Solaar install and udev reload are user-initiated
- Fixed command/launcher whitelists; arbitrary shell execution is not exposed

See [SECURITY.md](SECURITY.md) for reporting and the [Omarchy shell plugin manual](https://omarchy.org/manual/shell-plugins/) for the host contract.

## Install

### 1. Install the plugin

```sh
omarchy plugin add https://github.com/luizeof/omarchy-logicenter.git
omarchy plugin enable io.github.luizeof.logicenter
```

The plugin is cloned into:

```text
~/.config/omarchy/plugins/io.github.luizeof.logicenter/
```

### 2. Install Solaar (required for HID++ settings)

```sh
omarchy pkg add solaar
```

Without Solaar the bar can still show a Bluetooth battery overlay, but settings and actions need HID++ access. After installing Solaar, reconnect the device or toggle its Bluetooth channel so the udev rules apply.

### 3. Open the panel

- **Left click** the LogiCenter icon in the bar: summary popover.
- **Right click** the icon: full settings window.
- **Middle click**: refresh everything live from the device.

Or from a terminal:

```sh
omarchy-shell shell summon io.github.luizeof.logicenter '{}'
omarchy-shell shell hide io.github.luizeof.logicenter
```

## A shortcut and an app launcher entry

Add a keybinding in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + CTRL + M", "LogiCenter", "omarchy-shell shell summon io.github.luizeof.logicenter '{}'")
```

Optional: float the settings window and hide the shell titlebar. LogiCenter has its own **Close** button, so the extra window controls are redundant:

```lua
hl.window_rule({
  match = { title = "^LogiCenter$" },
  float = true,
  center = true,
  size = { 1100, 820 },
  ["hyprbars:no_bar"] = true,
})
```

Install the app icon, then add a desktop entry at `~/.local/share/applications/logicenter.desktop`:

```sh
mkdir -p ~/.local/share/icons/hicolor/scalable/apps
cp icons/logicenter.svg ~/.local/share/icons/hicolor/scalable/apps/
```

```ini
[Desktop Entry]
Type=Application
Name=LogiCenter
Comment=Logitech MX mouse and keyboard settings
Exec=omarchy-shell shell summon io.github.luizeof.logicenter {}
Icon=input-mouse
Terminal=false
Categories=Settings;HardwareSettings;
Keywords=logitech;mouse;keyboard;mx;mx master;mx keys;solaar;hid++;
```

Omarchy's app launcher reads the entry automatically.

## The settings window

### Point & scroll / Keyboard

- **Sensitivity** in 50 DPI steps, including 8K where the sensor supports it.
- **macOS-style acceleration** per mouse, stored with each profile.
- **SmartShift**, scroll inversion, high-resolution scroll, thumb-wheel direction.
- **Keyboard Fn swap**, backlight, platform layout, and Caps/Win/Insert locks.

### Buttons & actions / Keys & actions

- **Shortcut / sequence** — a key chord, or up to eight shortcuts.
- **Directional gestures** — click plus up/down/left/right. Each field accepts a shortcut or one action line.
- **Omarchy menu** — toggle, summon, or close the menu. Choose `root`, `system`, `theme`, `keybindings`, `region`, `about`, or a custom submenu id.
- **Omarchy command** — a fixed whitelist of built-in actions: night light, idle, bar, full-screen desktop, animations, do not disturb, screensaver, suspend, theme sync, screenshots, OCR, QR, screen recording, clipboard, emoji, keybindings, lock, logout, reboot, shutdown.
- **Launch app** — browser, terminal, files, editor, Spotify, Signal, 1Password, Discord, manual, system info, screensaver, or an `http(s)` URL as a web app.
- **Action sequence** — mix everything, one action per line.

**Per-app overrides:** save an **All apps** action first, then add overrides for a specific Hyprland app class.

**Presets:** every MX Master and MX Keys control gets suggested actions. Click a preset to fill the form, then **Save assignment**.

### Easy Switch

Rename paired computers. Names are stored on the device, so they follow you to every computer.

### Profiles

Save and restore hardware settings and the pointer acceleration choice. Profiles are local to this computer (`~/.config/logicenter/profiles.json`), not Logitech cloud profiles.

### Advanced

Additional scalar and keyed settings exposed by the device, plus HID++ rule handling.

## Action sequence syntax

```text
CTRL+c
menu toggle system
command nightlight-toggle
launch browser
launch webapp https://youtube.com
```

- A line without a prefix is a shortcut.
- `menu <toggle|summon|close> [route]`
- `command <id>` — IDs come from the **Omarchy command** dropdown.
- `launch <target> [url]` — targets come from the **Launch app** dropdown.
- Up to 16 steps.

Shortcut steps target the window focused when the action starts. Put them before a menu or launch step.

## Languages

LogiCenter ships with **English**, **Português (Brasil)**, and **Español** for the application chrome. Pick a language in the sidebar; the choice is stored in the bar entry settings and survives updates.

Translations live in [`I18n.js`](I18n.js). To add a language:

1. Copy the `en` table.
2. Translate the values.
3. Add the language to `LANGUAGES`.
4. Run `node test/settings_model.js` and open a pull request.

Unknown keys fall back to English, so a partial translation is always safe.

## Keyboard support

- Use `Ctrl+1` … `Ctrl+5` to jump between sections.
- `Tab` / `Shift+Tab` move through controls; `Enter` / `Space` activate.
- `Escape` closes the window.
- `Ctrl+R` refreshes.
- The sidebar has an explicit **Close** button and a language selector.
- MX Keys and MX Mechanical keys are discovered dynamically; the editor labels dictation, emoji, capture, and mic-mute controls and offers presets where an Omarchy command exists.

## Architecture

```text
omarchy-shell (Quickshell)
└── LogiCenter plugin
    ├── BarWidget.qml        bar icon + summary popover
    ├── Panel.qml            popover
    ├── MxSettings.qml       full settings window
    ├── ActionEditor.qml     action/preset editor
    ├── Model.js             status parsing and device/control profiles
    ├── I18n.js              translations
    ├── Service.qml          one shared service for all monitors
    ├── mxctl.py             HID++ helper and command spool
    ├── mxactions.py         shortcuts, menus, commands, launchers, sequences
    └── mxpointer.py         per-device pointer acceleration
```

- **Discovery** reads sysfs first (cheap, no HID++), then Solaar when the panel opens.
- **One helper** serves every bar widget and the settings window.
- **Actions** use temporary HID++ diversion and restore regular input when removed or when the helper exits.
- **Runtime files** live in `$XDG_RUNTIME_DIR/logicenter/`; user data lives in `~/.config/logicenter/`.

## Adding a new device

1. Connect the device with Solaar installed.
2. Open **Buttons & actions**. New controls appear automatically from `divert-keys`.
3. Add friendly labels and presets in `Model.js` (`controlLabel` / `controlPresets`).
4. Add a regression check in `test/settings_model.js` if the model has a unique control.
5. Run the tests and open a pull request.

There is no model allowlist to update for basic support; only the labels and presets are model-aware.

## Development

```sh
omarchy plugin validate .
python3 mxctl.py discover
python3 mxctl.py cleanup
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
```

The tests use synthetic HID++ packets, mocked control flags, and mocked Hyprland calls. They never change connected hardware.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| No device / empty panel | Install Solaar, reconnect the mouse, or right-click the bar icon to refresh. |
| No HID++ access | `omarchy pkg add solaar`, then reconnect the device or reload udev. |
| Action does not start | Remove the control's software assignment, set its Solaar rule handling to **Regular**, then save again. |
| Button stopped working after a crash | Set the control's rule handling to **Regular** in Solaar, or reconnect the device. |
| Panel is stale after a reconnect | Right-click the icon to refresh, or run `omarchy-shell shell summon io.github.luizeof.logicenter '{}'` again. |

## Credits

LogiCenter is a fork of [**MX Control**](https://github.com/zachwilke/omarchy-mxcontrol) by [Zach Wilke](https://github.com/zachwilke). The original project built the HID++ discovery, shared service, action runtime, pointer acceleration, and the first Omarchy UI. This fork adds the LogiCenter identity, a themed sidebar, languages, model presets, and the expanded action set.

Thank you, Zach. 🙏

- Original project: <https://github.com/zachwilke/omarchy-mxcontrol>
- Changelog: [CHANGELOG.md](CHANGELOG.md)
- Solaar: <https://github.com/pwr-Solaar/Solaar>
- Omarchy: <https://omarchy.org/>

## License

GPL-2.0-or-later. See [LICENSE](LICENSE). The original copyright notice and this fork's copyright are both preserved.
