# Architecture

LogiCenter is a native Omarchy shell plugin plus a small Python helper. It has
no standalone daemon, no cloud service, and no database. Quickshell owns the
UI; Python owns HID++ and Litra I/O.

This document explains the process model, the data flow, the state files, and
the rules that keep the plugin safe and predictable.

## Process model

```text
┌─────────────────────────────────────────────────────────────┐
│ omarchy-shell (long-lived Quickshell process)               │
│                                                             │
│  BarWidget.qml ──┐                                          │
│  Panel.qml      ─┼── Service.qml (one shared instance)      │
│  MxSettings.qml ─┘        │                                  │
│                           ├── reads $XDG_RUNTIME_DIR/...    │
│                           ├── writes command spool files    │
│                           └── starts one mxctl.py daemon    │
└───────────────────────────┬─────────────────────────────────┘
                            │
              ┌─────────────┴──────────────┐
              │ mxctl.py serve             │
              │  - Solaar / logitech_receiver
              │  - HID++ reads and writes  │
              │  - action runtime          │
              │  - pointer runtime         │
              │  - status.json publisher   │
              └─────────────┬──────────────┘
                            │
        ┌───────────────────┼────────────────────┐
        │                   │                    │
  /dev/hidraw*        Hyprland IPC        omarchy CLI
  Logitech HID++      pointer accel       menus/commands
        │
   lights.py (only when the Lights page or Setup page asks)
        │
  /dev/hidraw* (Litra, separate USB HID protocol)
```

Key properties:

- **One shell process.** The plugin never starts a second Quickshell.
- **One helper.** `Service.qml` coordinates a single `mxctl.py serve`
  process. A file lock prevents two helpers from serving at once; a second
  helper exits with code `3` and becomes a peer instead of fighting for the
  device.
- **Passive fallback.** On shells without plugin-service support, an in-file
  `Service` instance can be promoted to active duty. It performs discovery
  but does not run a second idle poller.
- **Short-lived processes.** `mxctl.py discover`, `mxctl.py cleanup`,
  `mxctl.py runtime-dir`, and `lights.py` are invoked only when needed. The
  steady state is the event-driven `serve` process.

## Startup lifecycle

1. The shell creates the plugin service. `Service.qml` computes the runtime
   directory from `$XDG_RUNTIME_DIR` (or `/run/user/<uid>`).
2. `mxctl.py runtime-dir` creates a private `0700` runtime directory and
   removes stale command files.
3. The service reloads `status.json` if it exists. This makes the bar show the
   last snapshot immediately while the helper starts.
4. If there is no snapshot, the service runs `mxctl.py discover`: a cheap
   sysfs scan plus a Bluetooth battery overlay. This produces a read-only
   device list quickly, without opening HID++.
5. The service starts `mxctl.py serve`. The helper opens HID++ handles,
   restores per-device settings, starts action and pointer runtimes, and
   publishes a live snapshot.
6. `status.json` is watched with `FileView`. Every helper write updates the
   bar, popover, and settings window without polling.

The helper heartbeats every 60 seconds and wakes on inotify events for the
runtime directory and `/sys/class/hidraw`. When an event arrives it re-reads
topology, drains commands, and publishes a new snapshot.

## Discovery layers

Discovery is deliberately layered so the UI can be useful before Solaar is
ready or before permissions are granted.

| Layer | Source | What it provides | When it runs |
| --- | --- | --- | --- |
| Sysfs | `/sys/class/hidraw/*/device/uevent` | Name, product ID, path, receiver kind, connection type | Every `discover` and topology change |
| Power supply | `/sys/class/power_supply/*` | Battery level/status for Bluetooth devices | Every serve wake, then HID++ fallback |
| Bluetooth | `Quickshell.Bluetooth` in `Service.qml` | Battery overlay when HID++ is not open | UI-side merge |
| Solaar / HID++ | `logitech_receiver` Python package | Settings, controls, host names, battery, serial/unitId | `serve` and explicit `discover` |
| Litra | `/sys/class/hidraw` vendor/product IDs | Glow/Beam/Beam LX power, brightness, temperature | Lights and Setup pages only |

Sysfs is cheap and never touches the device. HID++ is slower and can block on
a sleeping device, so it is confined to the helper and the explicit
`discover` command.

## Data flow

### Read path

```text
device ──HID++──> mxctl.py ──status.json──> FileView ──Model.parseStatus──> QML
```

`status.json` is an atomic replacement. The service ignores identical
payloads to avoid re-rendering the whole UI on every heartbeat.

The snapshot contains:

| Field | Purpose |
| --- | --- |
| `ok`, `installed`, `accessible`, `serving` | Health and dependency state |
| `ts` | Unix timestamp; the UI uses it to detect a stale snapshot |
| `message`, `lastError` | Human-readable state |
| `devices` | Read-only sysfs devices plus live HID++ devices |
| `adapters` | Receivers (Bolt, Unifying, Lightspeed, Nano) |
| `progress` | Startup progress for the panel |
| `profiles` | Saved setups |
| `actions`, `actionRuntime` | Action bindings and listener status |
| `pointer`, `pointerRuntime` | Pointer acceleration preferences and Hyprland status |
| `actionOptions` | Whitelisted commands, launchers, and menu routes |

A device entry normally includes `id`, `name`, `kind`, `connection`,
`productId`, `serial`, `unitId`, `path`, `online`, `battery`, `settings`, and
`readonly`. The stable identity is the HID++ `unitId` when available.

### Write path

```text
QML ──cmd-*.json──> inotify ──> mxctl.py serve ──HID++──> device
                                      │
                                      └──status.json──> QML
```

`Service.writeCmd()` serializes one JSON object per command to a
zero-padded nanosecond filename. The helper drains the spool in write order,
coalesces a burst into one reopen/read cycle, applies the commands, and
publishes a fresh snapshot.

The queue is intentional: rapid slider movement or repeated toggles must not
open competing HID++ handles. If the helper is not running, the service falls
back to a one-shot `mxctl.py discover` and reports the condition.

### Command operations

| `op` | Payload | Effect |
| --- | --- | --- |
| `set` | `device`, `setting`, optional `key`, `value` | Write one HID++ setting and remember it per device |
| `refresh` | — | Force a live re-read, bypassing Solaar's cache |
| `reopen` | — | Reopen handles and re-read topology |
| `rename-host` | `device`, `host`, `name` | Write an Easy Switch host name |
| `profile-save` | `name`, `device` | Snapshot hardware settings and pointer mode |
| `profile-apply` | `name` | Apply a saved setup |
| `profile-delete` | `name` | Delete a saved setup |
| `pointer-set` | `device`, `acceleration` | Apply a Hyprland pointer mode |
| `action-save` | `device`, binding fields | Validate, start a listener, persist |
| `action-delete` | `device`, `control`, `app` | Remove an assignment and restore input |

Unknown operations are ignored. Invalid payloads are validated before they
touch a device.

## Action runtime

`mxactions.py` owns the action listener. For each configured control it:

1. Opens an independent HID++ read handle so notifications do not consume
   replies on the command handles.
2. Diverts the control through `divert-keys` only while a binding needs it.
3. Distinguishes click from up/down/left/right movement.
4. Resolves the binding for the focused Hyprland app class, falling back to
   the `All apps` binding.
5. Executes whitelisted steps: shortcuts, menu actions, built-in commands,
   launchers, or a sequence.
6. Restores the control's normal input when the binding is removed, the
   device disconnects, or the helper exits.

Actions are stored in `~/.config/logicenter/actions.json`. The store is
validated on every load: unknown modes, oversized values, duplicate keys, and
overrides without a default are rejected. Arbitrary shell commands are not
accepted.

## Pointer runtime

`mxpointer.py` applies a per-device acceleration preference through
Hyprland IPC. It is a software setting, not a HID++ write, and it is separate
from hardware DPI. The preference is stored in
`~/.config/logicenter/pointer.json`, keyed by device identity. The runtime
reports which devices were applied and which are missing from the compositor.

## Litra runtime

`lights.py` is a standalone driver for the Litra USB HID protocol. It is not
part of the long-running helper and does not use Solaar. The Lights page calls
`lights.py list` and `lights.py set` directly; the Setup page calls
`lights.py rules-path` and the user-initiated udev installer.

This separation keeps a missing Litra device from delaying HID++ startup and
keeps the light protocol out of the action runtime.

## State files

| Path | Lifetime | Contents |
| --- | --- | --- |
| `$XDG_RUNTIME_DIR/logicenter/status.json` | Session | Latest snapshot |
| `$XDG_RUNTIME_DIR/logicenter/cmd-*.json` | Until drained | Command spool |
| `$XDG_RUNTIME_DIR/logicenter/mxctl.lock` | While serving | Single-helper lock |
| `~/.config/logicenter/devices.json` | Persistent | Per-device setting memory |
| `~/.config/logicenter/profiles.json` | Persistent | Named setups |
| `~/.config/logicenter/actions.json` | Persistent | Action bindings |
| `~/.config/logicenter/pointer.json` | Persistent | Pointer acceleration overrides |

The config directory is created with mode `0700`. Sensitive reads use
`O_NOFOLLOW`; oversized or malformed stores are ignored instead of crashing
the helper. Runtime files are removed by `mxctl.py cleanup` when the service
tears down.

## Failure and recovery

- **Solaar missing:** the helper publishes a read-only snapshot. The bar can
  still show a Bluetooth battery overlay. Setup explains how to install it.
- **Permission denied:** devices are listed as read-only with an actionable
  message. A udev reload or reconnect fixes access.
- **Device offline:** the helper keeps the last snapshot and marks the device
  offline. Per-device settings restore when it comes back.
- **Helper crash:** the service retries with exponential backoff (1 s to
  60 s). A restarted helper restores input diversions and per-device settings.
- **Stale snapshot:** the UI compares `ts` with the current time. A snapshot
  that is too old is treated as not live, and the panel offers a refresh.
- **Peer helper:** a second helper exits with code `3`; the service observes
  the active peer's heartbeat instead of spawning more processes.

## Design guardrails

- No writes to `/usr/share/omarchy`; plugins are self-contained.
- No install hooks, no symlinks, no automatic sudo.
- Package installation and udev reloads are explicit user actions.
- Fixed command and launcher whitelists.
- Runtime state in a private directory; user data in `~/.config/logicenter`.
- All hardware writes go through the helper, never directly from QML.
- The UI stays useful with no Solaar, no device, or no Litra access.

## Where to change what

| Goal | File |
| --- | --- |
| Bar icon, tooltip, click routing | `BarWidget.qml` |
| Summary popover | `Panel.qml` |
| Full settings window and navigation | `MxSettings.qml` |
| Action editor UI | `ActionEditor.qml` |
| Shared service, process control, status parsing | `Service.qml` |
| Device families, labels, presets, layouts | `Model.js` |
| Translations | `I18n.js` |
| HID++ discovery, writes, memory, profiles | `mxctl.py` |
| Action validation and execution | `mxactions.py` |
| Pointer acceleration | `mxpointer.py` |
| Litra driver | `lights.py` |
| udev access rules | `99-logicenter-litra.rules` |

See [DEVELOPMENT.md](DEVELOPMENT.md) for the local workflow and
[TESTING.md](TESTING.md) for the test map.
