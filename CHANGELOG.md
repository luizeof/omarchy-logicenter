# Changelog

All notable changes to LogiCenter are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

- Omarchy 4.5 / 4.6+ (Qt 6.12): theme colors are referenced as
  `Commons.Color.*`, since Qt 6.12's own `QtQuick.Color` type shadows the bare
  `Color` singleton.
- The bar widget spans the bar's thickness on vertical (left/right) bars.

### Docs

- Added the complete manual under [`docs/`](docs/README.md): architecture,
  development, actions, per-device memory, the device matrix, Litra, UI, i18n,
  testing, troubleshooting, publishing, release, FAQ, and glossary.
- Added [`AGENTS.md`](AGENTS.md) and repository skills under `.codex/skills/`
  for development, device support, actions, Litra, UI/i18n, and releases.
- Linked the manual from the README.

## [0.4.2] - 2026-11-29

### Fixed

- Recognize **POP Icon** by name even when the HID `kind` is `unknown`, so it
  lands in the Keyboard workspace instead of Other. The POP family label is
  now **POP Icon** (POP Icon Keys is the same family).
- Added regression checks for the name-only POP Icon classification and label.

### Changed

- Manifest version is now `0.4.2`.

## [0.4.1] - 2026-11-29

### Fixed

- Auto-select the first mouse or keyboard when a device of the active type
  appears. A keyboard connected while the Keyboard tab is open, or a mouse
  reconnecting while the Mouse tab is open, no longer leaves the workspace
  empty.

### Docs

- Completed the MX edition matrix (Business, Mac, and Mini variants) and added
  the borderless-window recommendation.
- Manifest version is now `0.4.1`.

## [0.4.0] - 2026-11-29

### Added

- **Separate Mouse, Keyboard, and Lights workspaces** — the sidebar starts with
  a type selector, and each type gets its own navigation: Cursor & wheel,
  Controls & shortcuts, Computers, Setups, and Fine tuning for mice; Keyboard,
  Keys & shortcuts, and the same device pages for keyboards; Litra devices and
  Setup for lights. The compact layout has the same type selector.
- **Per-device memory** — every hardware setting changed through the UI is
  stored in `~/.config/logicenter/devices.json` keyed by the stable HID++
  `unitId`. Settings are reapplied when the device opens or reconnects, for any
  number of connected mice and keyboards.
- **All-mouse labels and presets** — middle, back, forward, gesture,
  SmartShift, DPI, Actions Ring, and POP emoji controls get labels and presets
  across MX Master, Anywhere, Vertical, Ergo, Lift, and POP Mouse.
- **[Device and control matrix](docs/DEVICE-MATRIX.md)** — every MX mouse and
  keyboard family, the known CIDs, what is software-mappable, and what is only
  a hardware remap or a scroll axis.
- **Borderless settings window** — the recommended Hyprland rule hides the shell
  titlebar; LogiCenter has its own Close button.
- Stable identity preference: `unitId` before `serial`, so a Bluetooth
  reconnect cannot orphan an action or pointer preference.

### Changed

- The type tabs replace the grouped dropdown; the picker now lists only devices
  of the active type.
- Manifest version is now `0.4.0`.

### Tests

- 132 Python tests plus the JavaScript model checks, including per-device
  store round-trips, alias migration, restore/skip rules, and the full keyboard
  and mouse preset matrix.

## [0.3.1] - 2026-11-29

### Added

- **Full custom-key coverage for MX Keys and POP keyboards** — emoji variants
  (`260`–`264`, `419`–`422`), dictation (`259`), capture (`266`), mic mute
  (`284`), do not disturb (`285`), cut/copy/paste (`425`–`427`), AI (`436`),
  context menu (`234`), lock (`111`), and print screen (`191`).
- Emoji keys get Emoji picker/Clipboard presets; cut/copy/paste get
  `CTRL+x`/`CTRL+c`/`CTRL+v`; dictation gets `omarchy dictation toggle`.
- MX Master 3/3S buttons remain first-class triggers with the same presets as
  the MX Master 4.

### Changed

- Manifest version is now `0.3.1`.

## [0.3.0] - 2026-11-29

### Added

- **MX Keys / MX Mechanical / Craft keyboard profiles** — family detection,
  compact layouts, and friendly labels for AI, context-menu, print-screen,
  lock, play/pause, right-option, and calculator keys.
- **POP Keys / POP Icon Keys** — detected as the `pop` keyboard family with the
  compact layout, keyboard labels, and presets.
- **POP Mouse** — detected as the `pop` mouse family with button labels, an
  emoji preset, and a compact mouse layout.
- **Dictation action** — `dictation-toggle` runs `omarchy dictation toggle` and
  is available as a keyboard preset.

### Changed

- Manifest version is now `0.3.0`.
- Tests now cover the POP/MX keyboard families, labels, presets, and the
  dictation command.

## [0.2.1] - 2026-11-29

### Fixed

- Reopen stale Solaar device handles when a Bluetooth mouse/keyboard
  reconnects. The helper now retries at startup and on the 60-second heartbeat
  when the snapshot contains only a read-only hidraw entry, so the bar and
  settings window no longer look empty until a manual restart.
- Added regression checks for the writable-snapshot detector and the online
  MX hidraw check.

## [0.2.0] - 2026-11-28

### Added

- **Logitech Litra Glow / Beam / Beam LX** support through a built-in USB HID
  driver modeled on the open-source litra-rs protocol. No external CLI or
  binary is required. The new **Lights** page lists connected lights and
  controls power, brightness, and color temperature.
- **`lights.py`** internal driver with JSON output, hidraw discovery, report
  generation, and validated power/brightness/temperature commands. The helper
  is stdlib-only and tests use fake hidraw handles.
- **Lights navigation** with English, Portuguese (Brazil), and Spanish strings.
- Missing-permission states with an **Enable Litra access** button that installs
  the bundled `99-logicenter-litra.rules`.
- A new **Setup** page that manages Solaar (install, udev reload, rescan) and
  Litra access from one place.
- Hardware note in the README for the bundled udev rules and `video` group.

### Changed

- Manifest version is now `0.2.0`; the Litra driver is included in the plugin
  and the optional external `litra` CLI dependency is gone.
- The roadmap now treats Litra as implemented pending real-hardware validation.

## [0.1.1] - 2026-11-28

### Added

- [`SECURITY.md`](SECURITY.md) with private vulnerability reporting and the
  security model.

### Changed

- The README documents the Omarchy third-party plugin contract: unsandboxed
  execution, manifest validation, no symlinks or install hooks, no writes under
  `/usr/share/omarchy`, and fixed action whitelists.

## [0.1.0] - 2026-11-28

First public release. LogiCenter starts as a fork of
[MX Control](https://github.com/zachwilke/omarchy-mxcontrol) by Zach Wilke,
with a new identity, UI, languages, and an expanded action set.

### Added

- **LogiCenter identity** — new name, manifest, plugin id
  (`io.github.luizeof.logicenter`), app icon, configuration namespace
  (`~/.config/logicenter`), and runtime namespace (`$XDG_RUNTIME_DIR/logicenter`).
- **New bar mark and app icon** — an MX-style mouse over a keyboard deck, with
  SVG and 256/512 PNG exports.
- **Settings sidebar redesign** — icons per section, active accent, language
  selector, upstream credit, and an explicit **Close** button.
- **Languages** — English, Português (Brasil), and Español for the application
  chrome, stored in the bar entry settings.
- **Keyboard navigation** — `Ctrl+1` … `Ctrl+5` jump between sections,
  `Tab`/`Shift+Tab` move through controls, `Escape` closes, `Ctrl+R` refreshes.
- **Grouped device picker** — devices are grouped as **Mice**, **Keyboards**, and
  **Other devices**, and the bar popover labels each entry by type.
- **Action modes** — shortcut/sequence, directional gestures, Omarchy menu,
  built-in Omarchy command, app launcher, and mixed action sequence.
- **Omarchy menu control** — toggle/summon/close, with `root`, `system`, `theme`,
  `keybindings`, `region`, `about`, or a custom submenu route.
- **Built-in commands** — night light, idle, bar, full-screen desktop,
  animations, do not disturb, screensaver, suspend, theme sync, screenshots,
  OCR, QR, screen recording, clipboard, emoji, keybindings, lock, logout,
  reboot, shutdown.
- **Launchers** — browser, terminal, files, editor, Spotify, Signal, 1Password,
  Discord community, manual, system info, screensaver, and `http(s)` web apps.
- **Model profiles** — labels and presets for MX Master 3/3S/4, MX Keys,
  MX Keys S, MX Keys Mini, MX Mechanical, and Craft. The MX Master 4 Actions
  Ring button (control `416`) is labeled and ready for a menu, command, or app.
- **Keyboard presets** — emoji, screenshot/OCR, do-not-disturb, and lock for
  keyboard controls such as emoji, capture, and mic-mute keys.
- **Right-click opens settings** — left click keeps the summary popover,
  middle click refreshes.
- **Shortcut and app entry documentation** — a Hyprland binding and desktop
  entry for launching the settings window.
- **Tests** — 118 Python tests and the JavaScript model checks, including MX
  Master 3/3S/4 labels, presets, keyboard presets, translations, and grouped
  devices.

### Changed

- Runtime and configuration paths now use the LogiCenter namespace. Existing
  MX Control data is not migrated automatically.
- The settings window floats at 1100×820 on Omarchy when a matching window
  rule is present; the README includes the rule.

### Fixed

- Re-arm saved actions when a device's cached Solaar `online` flag is stale,
  instead of dropping the session until the next reconnect.
- Menu, command, and launcher actions no longer require a focused application
  window.

### Credits

- Upstream project: [MX Control](https://github.com/zachwilke/omarchy-mxcontrol)
  by [Zach Wilke](https://github.com/zachwilke).
- HID++ transport: [Solaar](https://github.com/pwr-Solaar/Solaar).
- Shell host: [Omarchy](https://omarchy.org/).

## [Unreleased]

### Planned

- More MX device profiles as hardware becomes available.
- Additional translations and a translation contribution guide.
- Optional per-device profiles imported from MX Control.
