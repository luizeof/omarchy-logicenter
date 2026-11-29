# Troubleshooting

Start with the narrowest check: is the helper running, does it see the device,
and can it open the device? Most issues are one of those three.

## Quick diagnostics

```sh
# Is a helper serving?
ls -l "$XDG_RUNTIME_DIR/logicenter"

# What does the last snapshot say?
python3 - <<'EOF'
import json, os
p = os.path.join(os.environ["XDG_RUNTIME_DIR"], "logicenter", "status.json")
d = json.load(open(p))
print("ok", d.get("ok"), "installed", d.get("installed"),
      "accessible", d.get("accessible"), "serving", d.get("serving"))
print("message:", d.get("message"))
for x in d.get("devices", []):
    print("-", x.get("id"), x.get("name"), x.get("kind"),
          "online" if x.get("online") else "offline",
          "readonly" if x.get("readonly") else "writable",
          len(x.get("settings") or []), "settings")
EOF

# Can the helper discover on its own?
python3 mxctl.py discover | python3 -m json.tool

# Do the devices exist at the kernel level?
ls -l /dev/hidraw*
```

Replace `mxctl.py` with the absolute path in the installed plugin if you are
not in the repository:

```sh
python3 ~/.config/omarchy/plugins/io.github.luizeof.logicenter/mxctl.py discover
```

## The plugin does not appear or does not load

| Check | Command / fix |
| --- | --- |
| Plugin installed | `omarchy plugin list` |
| Plugin enabled | `omarchy plugin enable io.github.luizeof.logicenter` |
| Manifest valid | `omarchy plugin validate ~/.config/omarchy/plugins/io.github.luizeof.logicenter` |
| Shell reloaded | `omarchy-shell shell reloadPlugins` |
| QML error | Check the shell log or `journalctl --user -f` |

A QML syntax error usually prevents the whole plugin from loading. The shell
log names the file and line. Fix it, then reload.

If the bar entry is missing but the plugin is enabled, remove and re-add the
bar widget from the Omarchy bar settings.

## No device in the panel

1. **Is the device connected?** Check `bluetoothctl devices Connected` or the
   USB receiver.
2. **Does sysfs see it?**

   ```sh
   for f in /sys/class/hidraw/hidraw*/device/uevent; do
     grep -E "HID_NAME|HID_ID" "$f"
   done
   ```

3. **Is Solaar installed?**

   ```sh
   python3 -c "import logitech_receiver; print(logitech_receiver.__file__)"
   ```

   If it fails, install it:

   ```sh
   omarchy pkg add solaar
   ```

4. **Reconnect the device.** Toggle the power switch or the Bluetooth channel
   so the udev rules and the HID++ handle are recreated.
5. **Force a refresh:** middle-click the bar icon, or use **Rescan** in Setup.

A device can appear with `readonly: true` briefly while the helper opens its
HID++ handle. The UI recovers within about 15 seconds. If it stays read-only,
see the permission section.

## “Solaar not installed” but it is installed

The helper imports the Python module, not the GUI. Check the same interpreter
the plugin uses:

```sh
python3 -c "import logitech_receiver; print('ok')"
```

If this works in your terminal but not in the shell, the shell may have a
different `PATH`/environment. Restart the shell session after installing
Solaar. On some systems the module lives in a distribution path that the
Omarchy package does not expose; install via `omarchy pkg add solaar` and
reload.

## No HID++ access / controls are read-only

Symptoms: the device is listed, settings are empty, and the UI says “Waiting
for device access”.

1. Check permissions:

   ```sh
   ls -l /dev/hidraw*
   groups
   ```

2. Install Solaar's udev rules (installing the package normally does this).
3. Reload udev and reconnect:

   ```sh
   sudo udevadm control --reload-rules
   sudo udevadm trigger
   ```

   The Setup page has a user-initiated **Reload udev** action.
4. Log out and back in if you were just added to a group.
5. If a `hidraw` node is root-only, do not chmod it by hand; fix the udev rule
   so it survives a reconnect.

## The helper is not serving / the panel is stale

The service starts `mxctl.py serve` on demand. A second helper exits with code
`3` and the service follows the active peer's heartbeat.

```sh
# Is the lock present?
ls -l "$XDG_RUNTIME_DIR/logicenter/mxctl.lock"

# Is a helper process alive?
pgrep -af "mxctl.py serve"

# Force a live re-read through the spool
printf '{"op":"refresh"}\n' | python3 mxctl.py write-cmd
```

If the helper is wedged:

```sh
# Close the panel, then:
python3 mxctl.py cleanup
omarchy-shell shell reloadPlugins
```

`cleanup` refuses to remove the runtime directory while a helper is alive. It
does not touch your settings.

A snapshot older than a few minutes is treated as stale. Reopen the panel or
middle-click the icon.

## A button action does not fire

1. Confirm the control appears in **Controls & shortcuts**.
2. Confirm the device is writable (not read-only).
3. Remove and re-save the assignment. This restores the control and recreates
   the diversion.
4. Check whether a Solaar rule owns the control. LogiCenter refuses to take
   over an existing diversion. In Solaar, set the control's rule handling to
   **Regular**, then save the action again.
5. Check `actionRuntime.error` in `status.json`.
6. Make sure the focused window belongs to the app class you scoped the
   override to. The `All apps` assignment is the fallback.

## A button stopped working after a crash

A diverted control can stay diverted if the helper died before restoring it.
Fix it in one of these ways:

- Open the action editor, remove the assignment, then save it again.
- In Solaar, set the control's rule handling to **Regular**.
- Disconnect and reconnect the device.
- Restart the shell so the helper starts cleanly.

The listener restores diversions on removal, disconnect, and normal shutdown;
a `SIGKILL` cannot run cleanup.

## Gestures fire as clicks or clicks fire as gestures

- A click fires on release, after the movement threshold is evaluated.
- Small jitter should not trigger a direction. If it does, the threshold may
  be too low for your device. Report the model and firmware.
- A gesture field that is empty does nothing; it does not fall back to the
  click action.
- Only gesture mode uses movement. In shortcut/menu/command/launch/sequence
  mode, movement is ignored.

## Shortcut actions go to the wrong window

Shortcut steps are pinned to the window focused when the action starts. If
focus changes before the step is sent, the action aborts instead of typing
into another app. Put shortcut steps before a menu or launch step in a
sequence; a menu or launch changes focus.

## Settings revert after reconnect

See [PER-DEVICE-MEMORY.md](PER-DEVICE-MEMORY.md). In short:

- The store is `~/.config/logicenter/devices.json`.
- The key is the HID++ `unitId`, not the Bluetooth MAC.
- `divert-keys` and `change-host` are intentionally not restored.
- If the device exposes a different setting name after reconnect, the stored
  value is skipped for that setting.
- Re-save the setting to create a fresh entry.

## Settings do not appear at all

The device may expose no settings because:

- Solaar cannot open it (permission or offline).
- The firmware does not implement the expected HID++ feature.
- The device is a receiver, not an end device.

Run `python3 mxctl.py discover` and inspect the device's `settings` array.
If it is empty, the helper cannot read settings; the UI is correctly showing a
read-only device.

## POP Icon is in “Other” or labeled MX

POP Icon is a Logitech POP keyboard, not an MX keyboard. Current versions
detect it by name even when the HID `kind` is `unknown`, and label the family
**POP Icon**. If you see otherwise:

```sh
python3 mxctl.py discover | python3 -m json.tool | grep -A5 -i "pop"
```

Confirm the plugin checkout is current:

```sh
cd ~/.config/omarchy/plugins/io.github.luizeof.logicenter
git log --oneline -1
```

Update with `omarchy plugin update io.github.luizeof.logicenter`, then reload
the shell.

## Litra light is not found

1. Confirm USB connection and the product ID:

   ```sh
   lsusb | grep -i logitech
   for f in /sys/class/hidraw/hidraw*/device/uevent; do
     grep -E "HID_NAME|HID_ID" "$f"
   done
   ```

   Expected IDs: `C900`, `C901`, `B901`, `C903`.
2. Run `python3 lights.py list`.
3. If no device is listed, the kernel does not expose a matching hidraw node.
   Try another USB port or cable.
4. If it is listed with a permission error, install the udev rule below.

## Litra permission denied

```sh
sudo install -Dm644 99-logicenter-litra.rules /etc/udev/rules.d/99-logicenter-litra.rules
sudo usermod -aG video "$USER"
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Reconnect the light. Log out and back in if you were added to `video`.

The Setup page's **Enable Litra access** runs the same steps in a visible
terminal. There is no silent sudo.

## Litra does not answer

- Some older Glow firmware ignores queries while the light is transitioning.
  Wait a second and rescan.
- A short or missing HID response is reported as a device error; try
  reconnecting the light.
- If another process holds the hidraw node, close it and rescan. LogiCenter
  opens the light only for the duration of a read or write.

## Window has no titlebar or cannot be closed

This is expected if you applied the recommended Hyprland rule:

```lua
["hyprbars:no_bar"] = true
```

Use the sidebar **Close** button, or `Escape`. To restore the shell titlebar,
remove that line from the window rule and reload Hyprland.

If the window is not floating or centered, check that the rule matches the
title exactly (`^LogiCenter$`) and that it is in the active Hyprland config.

## Keyboard shortcuts in the window do not work

- Click inside the window once; it is a `FocusScope`.
- A dropdown may be open; `Escape`/`Ctrl` shortcuts are suppressed while it is.
- `Ctrl+1…9` only reaches pages that exist for the current type. Lights has
  fewer pages.
- On a keyboard layout where `Ctrl` is remapped, use the physical Ctrl key.

## Language does not change

The language is stored in the bar entry settings. Close and reopen the window
after switching. If it still does not change, reload the shell. A cached QML
JS module can delay re-evaluation in development.

## How to report a bug

Include:

- LogiCenter version (`manifest.json` or the sidebar).
- Device model, connection (USB/Bluetooth/receiver), and firmware if known.
- Output of `python3 mxctl.py discover`.
- The relevant `status.json` fields (redact serial numbers if you prefer).
- Whether Solaar can see and control the device.
- The exact steps and what you expected.

Open an issue at
<https://github.com/luizeof/omarchy-logicenter/issues>.

See [FAQ.md](FAQ.md) for quick answers and
[ARCHITECTURE.md](ARCHITECTURE.md) for how the pieces fit together.
