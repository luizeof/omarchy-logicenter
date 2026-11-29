# Per-device memory

LogiCenter remembers the last value of every hardware setting, per device, and
reapplies it when that device opens or reconnects. This is the automatic
“put it back the way I left it” layer.

It is separate from **Setups**:

| Feature | Trigger | Scope | File |
| --- | --- | --- | --- |
| Per-device memory | Automatic on open/reconnect | One device, every stored setting | `devices.json` |
| Setups | Manual save/apply | Named snapshot, any device | `profiles.json` |
| Pointer acceleration | Automatic through Hyprland | One device, software only | `pointer.json` |
| Actions | Automatic through the listener | One device/control/app | `actions.json` |

## Why per-device memory exists

Many HID++ settings do not survive a power cycle, a Bluetooth reconnect, or a
battery change. A mouse can forget its DPI; a keyboard can forget its
backlight or Fn swap. LogiCenter writes the value to disk after every change
and replays it when the device returns.

This also makes the UI predictable: reopening the panel shows the value you
chose, not the firmware default.

## Where it lives

```text
~/.config/logicenter/devices.json
```

Created with the config directory in mode `0700`. The store is bounded to
256 KiB and every read refuses symlinks with `O_NOFOLLOW`.

Example:

```json
{
  "version": 1,
  "devices": {
    "07758D6A": {
      "name": "MX Master 4",
      "settings": {
        "dpi": 2100,
        "scroll-ratchet": true,
        "hires-smooth-invert": false
      },
      "updated": 1795953020
    }
  }
}
```

`updated` is a Unix timestamp of the last write.

## Identity

The canonical key is `device_id(dev)`:

1. HID++ `unitId` when present.
2. `serial` when there is no `unitId`.
3. The hidraw node name (`hidraw3`) as a last resort.
4. The device name as a final fallback.

`unitId` is preferred because it is stable across a Bluetooth reconnect. The
`serial` field can be the Bluetooth MAC on some Solaar handles, which is less
stable across adapters. Path names are only a fallback for devices that expose
no identity.

When an entry is found under an alias (serial or path) but the canonical
identity is now available, the helper migrates the entry to the canonical key
and removes the alias. This keeps old stores working after an upgrade.

## What is stored

Each setting is flattened to `name` or `name:key`:

| Setting shape | Stored key |
| --- | --- |
| Scalar (`dpi`, `scroll-ratchet`) | `dpi`, `scroll-ratchet` |
| Keyed (`reprogrammable-keys`, key `82`) | `reprogrammable-keys:82` |
| Multiple toggle (`disable-keyboard-keys`, key `10`) | `disable-keyboard-keys:10` |

The value is the normalized value returned by the HID++ write, not the raw UI
input. For a choice setting that is the id; for a range it is the number; for
a toggle it is a boolean.

## What is skipped

`DEVICE_STORE_SKIP` excludes settings that must not be replayed:

| Setting | Why |
| --- | --- |
| `divert-keys` | The action runtime owns diversion. Replaying an old diversion could leave a button stuck or fight Solaar. |
| `change-host` / `change_host` | Switching hosts on reconnect would move the device to another computer unexpectedly. |

Every other setting is eligible, including DPI, scroll direction, SmartShift,
Fn swap, backlight, and key mappings.

## Save path

Every successful `set` command goes through `apply_setting()` and then
`save_device_setting()`. The save happens in the helper, so a UI crash does
not lose the value. Failed writes are not saved.

`save_device_setting`:

1. Loads the store (missing or malformed means an empty store).
2. Looks up an entry by any known alias.
3. Migrates an alias entry to the canonical `device_id`.
4. Merges the new `name:key` value.
5. Updates `updated` and atomically replaces the file.

## Restore path

On startup, on a topology change, and after a reconnect the helper calls
`restore_all_device_settings()` for every online device:

1. Load the store.
2. Find the entry by alias or canonical key.
3. Attach the device's configuration feature.
4. Ensure settings are loaded from the device.
5. For each stored `name:key`, find the setting and apply it.
6. Skip `divert-keys` and `change-host`.
7. Count successes; report individual failures without aborting the rest.

Restore runs before the live snapshot is published, so the UI sees the
restored values. A slow device can delay the first snapshot briefly; the
panel shows startup progress.

## Reconnect behavior

A Bluetooth reconnect can produce a new hidraw path and a new Solaar handle
while the `unitId` stays the same. Because the store is keyed by `unitId`, the
settings are found again. The helper also reopens stale handles whose
`/dev/hidraw*` node disappeared.

If the device reconnects while the helper is running, inotify on
`/sys/class/hidraw` triggers a topology check, a reopen, and a restore.

## Failure modes

| Symptom | Cause | Behavior |
| --- | --- | --- |
| Setting reverts after reconnect | Store missing or entry under a different identity | Check `devices.json`; re-save the setting; report the device identity |
| Setting does not restore | Device does not expose that setting after reconnect | The entry is ignored for that device; other settings still restore |
| Restore is slow | Setting requires a device round-trip | The panel shows progress; the snapshot follows |
| Old value returns | Firmware refuses the write | The helper reports a friendly error; the UI can retry |
| Two devices share an identity | Firmware bug or cloned `unitId` | Use one device at a time; report the `unitId` |

Restore never blocks the UI forever. Failures are collected and reported, and
the helper continues with the next setting.

## Reset

To forget one device, remove its block from `devices.json`. To forget
everything, delete the file:

```sh
rm ~/.config/logicenter/devices.json
```

Then reconnect the device. The next change creates a fresh entry. Removing the
file does not reset the hardware; use **Setups** or Solaar to write defaults
if needed.

## Privacy

The store contains device names, stable IDs, and hardware settings. It does
not contain keystrokes, app usage, or telemetry. It stays on the computer.

## Tests

`test/test_device_store.py` covers:

- `unitId` as the canonical identity.
- Save/load round-trip.
- Alias migration to `unitId`.
- Restore applying saved settings and skipping `divert-keys`.

Run it with:

```sh
python3 -m unittest test.test_device_store -v
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for the surrounding data flow and
[FAQ.md](FAQ.md) for the difference between memory and setups.
