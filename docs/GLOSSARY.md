# Glossary

Terms used in the code, the UI, and the documentation.

## A

**Actions Ring**
The haptic button on the MX Master 4. Exposed as HID++ control `416`. It can
open the Omarchy menu or run any whitelisted action.

**Adapter**
A Logitech USB receiver (Bolt, Unifying, Lightspeed, Nano). The helper lists
adapters separately from the devices paired to them.

**Alias**
A secondary identity for a device (serial, hidraw node name). The per-device
store uses aliases only as a fallback and migrates them to the canonical
`unitId`.

## B

**Binding**
One action assignment: a device, a control, an optional app scope, and a mode
with its parameters. Stored in `actions.json`.

**Bolt**
Logitech's newer low-power USB receiver. Reported as a connection type.

## C

**CID / control ID**
The numeric HID++ identifier for a button or key, for example `82` for middle
click or `195` for the gesture button. IDs come from the device, not from a
hardcoded allowlist.

**Command spool**
The `cmd-*.json` files the UI writes and the helper drains in order. It keeps
rapid writes from opening competing HID++ handles.

**Control**
A button, key, or gesture that can be assigned an action. Usually a
`divert-keys` entry.

## D

**Daemon / helper**
`mxctl.py serve`. A long-running, event-driven Python process that owns HID++
access, the action runtime, the pointer runtime, and `status.json`. It is
started by the shell service, not by systemd.

**Devices store**
`~/.config/logicenter/devices.json`. Automatic per-device setting memory.

**Divert**
Tell HID++ to send a control's press as a notification instead of its normal
input. Required for software actions. LogiCenter diversions are temporary and
restored when the binding is removed or the helper exits.

**DPI**
Dots per inch. Pointer sensitivity. LogiCenter exposes it in 50-step
increments and offers 400/800/1200/1600/3200/8000 presets where supported.

## E

**Easy Switch**
Logitech's multi-host feature. Channels 1–3 can be renamed; the names are
stored on the device. HID++ controls `209–211`.

## F

**Fn swap**
A keyboard setting that makes the top row send media/special keys by default
and F1–F12 with Fn held.

**F-row**
The top row of a keyboard. Its layout differs by family: full, S, mini, or
POP.

## G

**Gesture button**
A button that supports click plus up/down/left/right movement. Control `195`
on most MX mice.

## H

**HID++**
Logitech's proprietary protocol for device settings, notifications, and
actions. Transported over USB, Bluetooth, or a receiver. LogiCenter accesses it
through Solaar's `logitech_receiver` library.

**hidraw**
The Linux `/dev/hidraw*` character device for a USB HID interface. HID++ and
Litra both use it, with different protocols and permissions.

**Hyprland IPC**
The compositor's socket API. Used to find the focused window/app class and to
apply pointer acceleration.

## L

**Litra**
Logitech's USB streaming lights: Glow, Beam, Beam LX. They use a small USB HID
protocol, not HID++. Controlled by `lights.py`.

**Litra Beam LX**
The Beam model with a rear RGB light. Rear RGB is detected but not exposed in
the first UI.

## M

**MX**
Logitech's premium mouse/keyboard line: MX Master, MX Anywhere, MX Keys, MX
Mechanical, MX Vertical, MX Ergo, Craft. MX is **not** the POP line.

**MX Control**
The upstream Omarchy plugin by Zach Wilke that LogiCenter forks.

## P

**Per-device memory**
The automatic replay of the last setting values when a device opens or
reconnects. Keyed by `unitId`.

**POP**
Logitech's compact, colorful keyboard/mouse line: POP Keys, POP Icon (POP Icon
Keys), POP Mouse. Different family from MX, with its own layout and presets.

**Pointer acceleration**
A software curve applied by Hyprland on top of hardware DPI. LogiCenter offers
a macOS-style mode per mouse. Stored in `pointer.json`.

**Profile / Setup**
A named snapshot of hardware settings and the pointer mode. Saved manually in
`profiles.json` and applied on demand.

## R

**Receiver**
See **Adapter**.

**Runtime directory**
`$XDG_RUNTIME_DIR/logicenter/` (usually `/run/user/<uid>/logicenter`). Holds
the live snapshot, command spool, and lock. Disposable.

## S

**Solaar**
The Linux Logitech HID++ utility and Python library. LogiCenter uses its
`logitech_receiver` module and udev rules. The Solaar GUI is not required.

**SmartShift**
Logitech's adaptive wheel ratchet. The wheel clicks at slow speeds and
free-spins at high speeds. Threshold and mode are HID++ settings.

**Status snapshot**
`status.json`. The helper's latest device list, settings, profiles, actions,
and runtime state. The UI watches this file.

## T

**Type workspace**
The Mouse, Keyboard, or Lights view in the settings window. Each has its own
device list and navigation.

## U

**udev rule**
A Linux rule that sets ownership/permissions for a device node. Solaar ships
HID++ rules; LogiCenter ships `99-logicenter-litra.rules` for Litra.

**unitId**
The stable HID++ device identity. Preferred over the Bluetooth MAC because it
survives a reconnect. Used as the key for per-device memory.

## W

**Whitelist**
The fixed set of Omarchy commands, launchers, and menu routes an action may
use. Arbitrary shell commands are not accepted.
