# Actions

Actions turn a mouse button or keyboard key into a shortcut, a menu, a
built-in Omarchy command, an app launch, or a sequence of those. This document
describes the data model, the editor, the runtime, and the exact whitelists.

Actions are implemented by `mxactions.py`, stored in
`~/.config/logicenter/actions.json`, and edited in `ActionEditor.qml`.

## The binding model

One binding is one row:

```json
{
  "device": "07758D6A",
  "control": "195",
  "app": "",
  "mode": "shortcut",
  "shortcut": "CTRL+c",
  "gestures": {}
}
```

| Field | Meaning |
| --- | --- |
| `device` | Stable device identity (`unitId`, serial, or path alias) |
| `control` | HID++ control ID as a string (`"82"`, `"195"`, `"416"`) |
| `app` | Empty for the global assignment, or a Hyprland app class |
| `mode` | `shortcut`, `gesture`, `menu`, `command`, `launch`, `sequence` |
| `shortcut` | Newline-separated shortcut steps for shortcut/gesture-click |
| `gestures` | Map of `up`, `down`, `left`, `right` to action steps |
| `verb`, `route` | Menu mode |
| `command` | Command mode |
| `target`, `url` | Launch mode |
| `steps` | Sequence mode |

A control must have one **All apps** row before an app-specific override can
be saved. This guarantees the button still works outside that app.

The store is capped at 128 bindings and 16 steps per sequence. Values are
length-checked and every row is re-validated on load.

## Modes

### Shortcut (`shortcut`)

A key chord or a short chain, one per line:

```text
CTRL+c
SUPER+Return
```

The runtime sends each line as a shortcut. Use this for copy/paste, window
management, or an app-specific chord. Up to 16 lines are accepted.

### Gestures (`gesture`)

Click plus four directions. The click field and each direction accept one or
more action lines. A direction fires only when the pointer moved past the
gesture threshold before the button was released; a press without movement is
a click.

```text
# click
CTRL+c

# up
menu toggle root

# down
command screenshot-region
```

Only gesture mode gives meaning to movement. In every other mode a click is a
normal press and movement is ignored.

### Menu (`menu`)

Toggle, summon, or close the Omarchy menu:

```text
menu toggle root
menu summon system
menu close
```

Routes: `root`, `system`, `theme`, `keybindings`, `region`, `about`, or a
custom submenu id. The verb must be `toggle`, `summon`, or `close`.

### Command (`command`)

Run a whitelisted Omarchy command. The value is a command ID, not a shell
string.

### Launch (`launch`)

Open a whitelisted app. `webapp` accepts an `http(s)` URL. Other targets ignore
the URL.

### Sequence (`sequence`)

A mixed list, one action per line:

```text
CTRL+c
menu toggle system
command nightlight-toggle
launch browser
launch webapp https://youtube.com
```

A line without a prefix is a shortcut. Prefixes are `menu`, `command`, and
`launch`. Steps execute in order and stop on the first error.

## Whitelists

### Omarchy commands

| ID | Runs | Label |
| --- | --- | --- |
| `nightlight-toggle` | `omarchy toggle nightlight` | Toggle night light |
| `idle-toggle` | `omarchy toggle idle` | Toggle idle / stay awake |
| `idle-stay-awake` | `omarchy toggle idle stay-awake` | Stay awake |
| `bar-toggle` | `omarchy toggle bar` | Toggle the bar |
| `fullscreen-desktop-toggle` | `omarchy toggle fullscreen desktop` | Toggle full-screen desktop |
| `animations-toggle` | `omarchy toggle animations` | Toggle animations |
| `notifications-silence` | `omarchy toggle notification silencing` | Toggle do not disturb |
| `screensaver-toggle` | `omarchy toggle screensaver` | Toggle screensaver |
| `suspend-toggle` | `omarchy toggle suspend` | Toggle suspend |
| `theme-sync-toggle` | `omarchy toggle theme sync` | Toggle theme sync |
| `screenshot-region` | `omarchy capture screenshot region` | Screenshot: region |
| `screenshot-smart` | `omarchy capture screenshot smart` | Screenshot: smart |
| `screenshot-window` | `omarchy capture screenshot windows` | Screenshot: window |
| `screenshot-fullscreen` | `omarchy capture screenshot fullscreen` | Screenshot: full screen |
| `screenshot-scroll` | `omarchy capture screenshot scroll` | Screenshot: scrolling |
| `ocr-text` | `omarchy capture text` | Copy text from screen (OCR) |
| `qr-scan` | `omarchy capture qr` | Scan a QR code |
| `screenrecord-start` | `omarchy capture screenrecording --fullscreen` | Start screen recording |
| `screenrecord-stop` | `omarchy capture screenrecording --stop-recording` | Stop screen recording |
| `clipboard` | `omarchy menu clipboard` | Open the clipboard |
| `emoji` | `omarchy menu emoji` | Open the emoji picker |
| `dictation-toggle` | `omarchy dictation toggle` | Toggle dictation |
| `keybindings` | `omarchy menu keybindings` | Open keybindings |
| `lock` | `omarchy system lock` | Lock the system |
| `logout` | `omarchy system logout` | Log out |
| `reboot` | `omarchy system reboot` | Reboot |
| `shutdown` | `omarchy system shutdown` | Shut down |

### Launchers

| ID | Runs | Label |
| --- | --- | --- |
| `browser` | `omarchy launch browser` | Default browser |
| `terminal` | `omarchy launch terminal` | Terminal |
| `files` | `omarchy launch files` | Files |
| `editor` | `omarchy launch editor` | Editor |
| `spotify` | `omarchy launch spotify` | Spotify |
| `signal` | `omarchy launch signal` | Signal |
| `1password` | `omarchy launch 1password` | 1Password |
| `discord-community` | `omarchy launch discord community` | Discord community |
| `manual` | `omarchy launch manual` | Omarchy manual |
| `about` | `omarchy launch about` | System info |
| `screensaver` | `omarchy launch screensaver` | Screensaver |
| `webapp` | `omarchy launch webapp` | Web app |

### Menu routes

`root`, `system`, `theme`, `keybindings`, `region`, `about`. A custom
submenu id matching `[A-Za-z0-9_.-]{1,80}` is also accepted.

## Presets

The editor offers quick presets per control. They fill the form; they do not
save automatically. Presets are model-aware in `Model.js`:

| Control | Example presets |
| --- | --- |
| Middle / back / forward | Back, Next tab, Clipboard, middle click |
| Gesture button | Swipe gestures, Back, Clipboard |
| SmartShift | Toggle SmartShift, Do not disturb |
| Actions Ring (MX Master 4, `416`) | Open Omarchy menu, System menu, Clipboard, Emoji |
| Emoji key | Emoji picker, Clipboard |
| Dictation key | `omarchy dictation toggle`, Clipboard |
| Capture key | Screenshot region, OCR |
| Mic mute | Do not disturb, Lock |
| AI key | Omarchy menu, Clipboard |
| Cut / Copy / Paste | `CTRL+x`, `CTRL+c`, `CTRL+v`, Clipboard |

A preset that needs a control the device does not expose is not offered.

## Runtime behavior

- **Diversion.** The listener diverts a control only while a binding exists.
  Removing the last binding restores regular input.
- **Independent handle.** Actions use a separate HID++ read handle so
  notifications do not steal replies from the command handle.
- **Click on release.** A click fires when the button is released, so a
  gesture can be recognized first.
- **Movement threshold.** Small jitter does not turn a click into a swipe.
- **Focus pinning.** Shortcut steps capture the focused window when the action
  starts and abort if focus changes before the shortcut is sent.
- **App resolution.** The focused Hyprland class selects an override; a
  missing override falls back to `All apps`.
- **Restore on exit.** The listener restores diversions on removal,
  disconnect, and helper shutdown.
- **Failure isolation.** An action that fails does not stop the listener. The
  error is reported in `actionRuntime.error`.

The listener refuses to take over a diversion already owned by a Solaar rule.
If a button stops working after a crash, remove and re-save the assignment, or
set the control to **Regular** in Solaar.

## Validation rules

- `device` is required and must not exceed 160 characters.
- `control` must be a positive integer below 65536.
- `app` must not contain control characters.
- Modes must be one of the six known values.
- A gesture direction must contain a valid step.
- A menu verb must be `toggle`, `summon`, or `close`; a route must match the
  route pattern.
- A command, launcher, or menu route must exist in the whitelist.
- A web app URL must be `http` or `https`.
- Sequences are capped at 16 steps; the store is capped at 128 bindings.

Invalid data is rejected before any device write. The existing store is left
untouched.

## Web app URLs

`launch webapp https://example.com` passes the URL to `omarchy launch webapp`.
Only `http` and `https` are accepted. A malformed URL, a `file:` URL, or a
shell metacharacter is rejected.

## Testing actions

```sh
python3 -m unittest test.test_actions -v
```

The tests cover shortcut normalization, overrides, gestures, menu/command/
launch/sequence validation, click-on-release, movement thresholds, focus
pinning, error handling, diversion restore, and the whitelists. They use
synthetic packets and mocked processes; no hardware changes.

See [DEVICE-MATRIX.md](DEVICE-MATRIX.md) for which controls each model
exposes.
