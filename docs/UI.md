# User interface

LogiCenter has three surfaces: the bar widget, the summary popover, and the
settings window. All three share one `Service` instance and one helper.

The UI follows Omarchy's theme, spacing, and motion. It does not ship its own
color palette; colors come from `Commons.Color`, spacing from `Style`, and typography
from the host.

## Surfaces

| Surface | File | Purpose |
| --- | --- | --- |
| Bar widget | `BarWidget.qml` | Icon, tooltip, battery badge, click routing |
| Summary popover | `Panel.qml` | Quick status, device picker, shortcut to settings |
| Settings window | `MxSettings.qml` | Full device workspace |
| Action editor | `ActionEditor.qml` | Trigger assignment form |
| Icon painter | `MxIcon.qml` | Themed mouse glyph |

## Bar widget

The icon is a Logitech mouse glyph painted with the current theme color. It
shows a low-battery badge when the selected device is at or below 20%.

| Input | Behavior |
| --- | --- |
| Left click | Toggle the summary popover |
| Right click | Open the full settings window |
| Middle click | Force a live refresh |
| Hover | Warm up the helper (import Solaar, start the daemon) |

The right-click path preserves the selected device: if the popover has a
device, the settings window opens on that device. Left click never starts a
second helper.

Tooltip content: device name, connection type, and battery percentage. With no
device it says “No Logitech device”; without Solaar it says “LogiCenter —
install Solaar”.

## Summary popover

`Panel.qml` is a compact status card:

- Selected device name, connection, and battery.
- A device picker grouped into mice, keyboards, and other devices.
- A short list of primary readings (DPI, battery, backlight, and so on).
- Buttons for refresh, settings, and close.
- Read-only and “waiting for access” states.
- Startup progress while the helper opens devices.

Opening the popover calls `ensureDaemon()` and reloads the snapshot. It does
not force a live HID++ read; that is reserved for an explicit refresh.

The popover persists the selected device into the bar entry settings, so the
choice survives a shell restart.

## Settings window

`MxSettings.qml` is a `PanelWindow` with its own sidebar and content area.
It is designed to be floated and centered by Hyprland.

### Type workspaces

The top of the window has three type tabs:

| Tab | Shows |
| --- | --- |
| **Mouse** | Mouse devices and mouse-only pages |
| **Keyboard** | Keyboards, including MX Keys, MX Mechanical, Craft, POP Keys, and POP Icon |
| **Lights** | Litra lights |

Selecting a type changes the sidebar. A mouse never shows keyboard-only rows;
a keyboard never shows pointer settings. Each type keeps its own device
selection.

The compact layout uses the same three-way selector, so the workspace model is
identical on narrow windows.

### Navigation

For mouse and keyboard workspaces:

| Page | Mouse | Keyboard |
| --- | --- | --- |
| Device | Cursor & wheel | Keyboard |
| Actions | Controls & shortcuts | Keys & shortcuts |
| Computers | Easy Switch hosts | Easy Switch hosts |
| Setups | Saved profiles | Saved profiles |
| Fine tuning | Extra settings | Extra settings |
| Setup | Dependencies and access | Dependencies and access |

The Lights workspace has **Litra devices** and **Setup**.

### Keyboard navigation

| Shortcut | Action |
| --- | --- |
| `Ctrl+1` … `Ctrl+9` | Jump to the numbered sidebar page |
| `Ctrl+R` | Force a live refresh |
| `Escape` | Close the window |
| `Tab` / `Shift+Tab` | Move focus |
| `Enter` / `Space` | Activate the focused control |

The window is a `FocusScope`, so these bindings work without clicking first.
They are suppressed while a dropdown is open.

### Sidebar

The sidebar contains:

- The LogiCenter mark and version.
- The three type tabs.
- The current type's pages with icons and one-line descriptions.
- Language selector.
- Upstream credit: “Built on MX Control by Zach Wilke”.
- An explicit **Close** button.

The Close button exists because the shell titlebar is hidden by the
recommended Hyprland rule. Closing hides the plugin window; it does not kill
the helper.

### Empty and read-only states

- **No mouse / no keyboard:** a friendly empty state with a hint and a rescan
  button. The type tab remains selectable.
- **No Solaar:** the panel lists sysfs devices as read-only and points to
  Setup.
- **No permission:** devices are visible but controls are disabled with an
  explanation.
- **Offline device:** the last snapshot stays visible with an offline marker.
- **No Litra:** the Lights page explains what to connect.
- **Litra permission denied:** the page explains the udev rule and the video
  group.

The UI never hides a connected device just because it cannot write to it.

### Layout and sizing

- Wide layout at `window.width >= Style.space(900)`: persistent sidebar.
- Compact layout below that: type selector and page selector in the header.
- Minimum window: `560 × 520`.
- Maximum window: `1400 × 1200`.
- Scroll position resets when the page changes.

### Window rule

LogiCenter looks best floated, centered, and without the shell titlebar. The
recommended Hyprland rule:

```lua
hl.window_rule({
  match = { title = "^LogiCenter$" },
  float = true,
  center = true,
  size = { 1100, 820 },
  ["hyprbars:no_bar"] = true,
})
```

The `hyprbars:no_bar` property removes the shell titlebar and its close
button. The sidebar **Close** button remains, so the window is still easy to
dismiss.

## Device header

The header shows the device's own HID name, connection type, and battery. It
uses the device name rather than a generic family label, so an MX Master 4, an
MX Keys S, and a POP Icon all read correctly.

A small note explains per-device memory: settings are restored after a
reconnect.

## Workspace content

### Mouse

- DPI with 50-step sensitivity and 8K presets where supported.
- macOS-style pointer acceleration (software, per device).
- SmartShift and ratchet behavior.
- Scroll inversion, high-resolution scroll, thumb-wheel direction.
- Battery and connection.
- Actions for divertable buttons.
- Easy Switch host names.
- Setups.
- Fine tuning for remaining HID++ settings.

### Keyboard

- Fn swap, backlight, platform layout.
- Caps/Win/Insert locks where exposed.
- Battery and connection.
- Actions for custom keys (emoji, dictation, capture, mic mute, AI, and so
  on).
- Easy Switch host names.
- Setups.
- Fine tuning for remaining HID++ settings.

### Lights

- One card per Litra.
- Power, brightness percentage, color temperature.
- Access guidance and rescan.
- No device picker; lights are independent of mice and keyboards.

### Setup

- Solaar status and install action.
- Device access status.
- udev reload.
- Litra access and rules path.
- Rescan.
- Language and credits.

The install and udev actions open a visible terminal. There is no silent sudo.

## Visual language

- Cards use theme surfaces and subtle borders, not hardcoded colors.
- Icons are glyphs or the themed mouse painter.
- Motion follows the host's duration/easing tokens.
- The selected type and page use the theme accent.
- Battery uses the urgent color only when low.
- Text is plain HID text with `&`, `<`, and `>` escaped before display.

## Accessibility and robustness

- Every action has a text label, not only an icon.
- Focus is visible and keyboard-reachable.
- Long device names wrap rather than overflow.
- The UI survives a missing helper, missing Solaar, and missing devices.
- The UI never blocks on a device write; it shows progress and refreshes from
  the snapshot.
- A stale `status.json` is detected by timestamp and treated as not live.

## Adding UI

1. Add the row or card to `MxSettings.qml` in the correct page and type.
2. Put every user-visible string in `I18n.js`.
3. Use a `Model.js` helper for formatting or bounds.
4. Send writes through `Service.writeCmd`, not a raw process.
5. Check the compact layout at `560 px` width.
6. Check with no device connected.
7. Reload the shell and look for QML warnings.

See [I18N.md](I18N.md) for translations and [DEVELOPMENT.md](DEVELOPMENT.md)
for the reload loop.
