# FAQ

### Is LogiCenter affiliated with Logitech?

No. It is an independent community project. It is not affiliated with or
endorsed by Logitech. “Logitech”, “MX”, “Litra”, and the device names are
trademarks of their owners.

### Is this MX Control?

It is a fork. The original
[MX Control](https://github.com/zachwilke/omarchy-mxcontrol) by Zach Wilke
built the HID++ discovery, shared service, action runtime, pointer
acceleration, and the first UI. LogiCenter adds a new identity, a type-based
workspace (Mouse / Keyboard / Lights), translations, model labels and presets,
an internal Litra driver, per-device memory, and a separate repository.
Upstream credit is preserved in `NOTICE`, the README, and the sidebar.

### Do I need Solaar?

For HID++ settings and actions, yes. Solaar provides the `logitech_receiver`
Python library and the udev rules that let your user open the device.

Without Solaar, LogiCenter can still:

- Show a Bluetooth battery overlay from sysfs/BlueZ.
- Show read-only device names.
- Control Litra lights (separate USB HID protocol).

The Setup page explains the dependency and offers the install command. The
Solaar GUI is not required.

### Do I need the Litra CLI?

No. `lights.py` speaks the Litra USB HID protocol directly. There is no
external `litra` binary, no npm package, and no background light daemon.

### Does it work over Bluetooth and USB?

Yes. HID++ works over USB, Bluetooth, and Logitech receivers (Bolt, Unifying,
Lightspeed). Litra is USB-only.

### Why does the device show as read-only for a few seconds?

The helper publishes a cheap sysfs snapshot first, then opens HID++ and
publishes the full one. The UI recovers within about 15 seconds. If it stays
read-only, the user cannot open the hidraw node; see
[TROUBLESHOOTING.md](TROUBLESHOOTING.md).

### Why does a setting revert after reconnect?

The device forgot it. LogiCenter stores every write in
`~/.config/logicenter/devices.json` and restores it on reconnect. If the
restore fails, the device may use a different setting name or refuse the
write. See [PER-DEVICE-MEMORY.md](PER-DEVICE-MEMORY.md).

### What is the difference between per-device memory and Setups?

Per-device memory is automatic: the last value of each setting is replayed
when the device returns. A Setup is a named snapshot you save and apply
manually. Setups can include hardware settings and the pointer acceleration
choice.

### Why is POP Icon not MX?

POP Icon (and POP Icon Keys) is a Logitech POP keyboard, a different product
line from MX. It uses the same HID++ transport and many of the same custom
keys, but it has a compact layout and its own labels and presets. LogiCenter
detects it by name and puts it in the **Keyboard** workspace, labeled
**POP Icon**, not MX.

### Why can't I remap left and right click?

Diverting the primary clicks would break normal clicking system-wide. They are
hardware-remap only. Middle, back, forward, gesture, SmartShift, DPI, Actions
Ring, and keyboard custom keys are software-mappable when the firmware exposes
them.

### Why doesn't the thumb wheel appear as a button?

It is a scroll axis, not a button. You can invert it and choose its HID++
scroll mode.

### Why does the Actions Ring only appear on MX Master 4?

The haptic/Actions Ring control is specific to that model. It is exposed as
control `416`. Other MX mice have a gesture button (`195`) instead.

### Can I run arbitrary shell commands from an action?

No. Actions use a fixed whitelist of Omarchy commands, launchers, menu routes,
and shortcuts. This is deliberate: the action store is user data, but a
crafted file should not become command execution.

### How do I add a new device?

Usually you do not need code: controls come from the device's HID++ features.
If labels or presets are missing, add them in `Model.js` and a test in
`test/settings_model.js`. See [DEVICE-MATRIX.md](DEVICE-MATRIX.md) and
[DEVELOPMENT.md](DEVELOPMENT.md).

### How do I add a language?

Copy the `en` table in `I18n.js`, translate it, and add the code to
`LANGUAGES`. Missing keys fall back to English. See [I18N.md](I18N.md).

### Where are my settings stored?

```text
~/.config/logicenter/devices.json   per-device memory
~/.config/logicenter/profiles.json  named setups
~/.config/logicenter/actions.json   action bindings
~/.config/logicenter/pointer.json   pointer acceleration
```

Runtime state lives in `$XDG_RUNTIME_DIR/logicenter/` and is disposable.

### Does it send telemetry?

No. There are no accounts, no cloud sync, no analytics, and no network calls.

### Does it install packages automatically?

No. The Setup page offers an install action that opens a visible terminal. It
never runs sudo silently and has no install hook.

### Why is the titlebar gone?

The recommended Hyprland rule sets `hyprbars:no_bar`, because LogiCenter has
its own sidebar **Close** button. Remove that line to restore the shell
titlebar.

### How do I close the window?

Use the sidebar **Close** button or press `Escape`. The plugin window hides;
the helper keeps running for the bar.

### How do I update?

```sh
omarchy plugin update io.github.luizeof.logicenter
omarchy-shell shell reloadPlugins
```

Check the latest release:
<https://github.com/luizeof/omarchy-logicenter/releases>

### How do I uninstall?

```sh
omarchy plugin disable io.github.luizeof.logicenter
omarchy plugin remove io.github.luizeof.logicenter
```

Optionally remove `~/.config/logicenter/` to delete saved settings, actions,
and setups. Remove the Hyprland rule and desktop entry if you added them.

### Does it support Windows/macOS?

No. It is an Omarchy (Linux/Quickshell) plugin. The HID++ helper is portable
Python, but the UI and window integration are Omarchy-specific.

### Is it safe?

It runs as your user inside the shell, with the same access as your account.
It follows the Omarchy plugin rules, avoids arbitrary command execution, and
keeps runtime files private. Read the source before installing any third-party
plugin. See [SECURITY.md](../SECURITY.md).

### Where do I report a bug?

<https://github.com/luizeof/omarchy-logicenter/issues>

Include the version, device model, connection, `mxctl.py discover` output, and
whether Solaar can control the device.
