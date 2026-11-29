# Development

This guide covers the local checkout, the edit/test/reload loop, coding
conventions, and the common extension points. It assumes an Omarchy 4
installation with the Quattro shell.

## Prerequisites

| Tool | Why |
| --- | --- |
| Omarchy 4+ | Plugin host, `omarchy` CLI, Quickshell shell |
| Python 3.12+ | `mxctl.py`, `mxactions.py`, `mxpointer.py`, `lights.py` |
| Node.js 20+ | `Model.js` and `I18n.js` test harness |
| Solaar | HID++ transport (`logitech_receiver`) and udev rules |
| Git | Plugin install from a repository |
| `omarchy` CLI | `plugin validate`, `pkg add`, shell reload |

Install Solaar through Omarchy rather than a distribution package so the udev
rules match the host:

```sh
omarchy pkg add solaar
```

The Python code uses only the standard library plus Solaar's
`logitech_receiver` when HID++ is needed. There is no virtualenv and no
`requirements.txt`.

## Get the source

```sh
git clone https://github.com/luizeof/omarchy-logicenter.git
cd omarchy-logicenter
```

`omarchy plugin add` expects a Git URL. For development, install the published
repository and edit a separate clone:

```sh
omarchy plugin add https://github.com/luizeof/omarchy-logicenter.git --enable
git clone https://github.com/luizeof/omarchy-logicenter.git ~/Work/logicenter
```

If you are already using the Git-installed copy, the fastest loop is:

```sh
cd ~/.config/omarchy/plugins/io.github.luizeof.logicenter
git fetch origin
git reset --hard origin/main
omarchy-shell shell reloadPlugins
```

Do not edit the installed checkout for permanent work; edit the clone and
push, then update the checkout.

## Repository map

```text
.
├── manifest.json              plugin contract, bar schema, dependencies
├── BarWidget.qml              bar icon and click routing
├── MxIcon.qml                 icon painter
├── Panel.qml                  summary popover
├── MxSettings.qml             full settings window, type workspaces
├── ActionEditor.qml           action trigger editor and presets
├── Service.qml                shared service, helper lifecycle, status
├── Model.js                   parsing, families, labels, presets, layouts
├── I18n.js                    EN / PT-BR / ES dictionaries
├── mxctl.py                   HID++ discovery, writes, memory, profiles
├── mxactions.py               action validation and execution
├── mxpointer.py               pointer acceleration
├── lights.py                  internal Litra USB HID driver
├── 99-logicenter-litra.rules  udev access for Litra
├── icons/                     app icon (SVG + PNG)
├── docs/                      this manual
├── test/                      Python and JavaScript tests
└── .codex/skills/             repository agent skills
```

## The edit/test/reload loop

1. Make the change in the clone.
2. Run the fast checks:

   ```sh
   python3 -m unittest discover -s test -v
   node test/settings_model.js
   node test/plain_hid_text.js
   omarchy plugin validate .
   ```

3. Copy or reset the installed checkout to the same commit.
4. Reload the shell:

   ```sh
   omarchy-shell shell reloadPlugins
   ```

5. Open the UI:

   - Right-click the bar icon, or
   - `omarchy-shell shell summon io.github.luizeof.logicenter '{}'`, or
   - your `SUPER + CTRL + M` binding.

6. Watch the shell log for QML warnings. If the shell does not print to your
   terminal, run `journalctl --user -f` while reloading, or start a temporary
   `omarchy-shell` from a TTY.

### Helper-only loop

You do not need to reload the shell to test the Python helper:

```sh
python3 mxctl.py discover | python3 -m json.tool
python3 mxctl.py status | python3 -m json.tool
python3 mxctl.py runtime-dir
python3 mxctl.py serve
```

`serve` is long-running. Stop it with `Ctrl+C`; the shell service will start
its own copy again when needed.

### Litra loop

```sh
python3 lights.py list | python3 -m json.tool
python3 lights.py rules-path | python3 -m json.tool
python3 lights.py set --id <id> --on --brightness-percent 50 --temperature 4000
```

## Coding conventions

### QML

- Use `qs.Commons` and `qs.Ui` primitives. Follow the theme through `Style`
  rather than hardcoding colors, radii, or font sizes.
- Keep the settings window usable at the compact breakpoint
  (`window.width < Style.space(900)`).
- Put user-visible text in `I18n.js`; do not hardcode English in new rows.
- Use `Model.js` helpers for parsing and formatting. Do not duplicate status
  parsing in QML.
- Avoid starting processes from view code when a `Service` method exists.
- Keep `Service.qml` passive-safe: in-file fallback instances must not spawn
  an idle poller or a second daemon.

### JavaScript (`Model.js`, `I18n.js`)

- Plain ES5-compatible syntax. No imports, no Node APIs, no `let`/`const` in
  `Model.js`; the file is loaded by QML's JS engine.
- Keep functions pure. They are unit-tested with Node.
- Prefer explicit string IDs (`"195"`, `"416"`) over numeric comparisons.
- When adding a family or layout, add a test in `test/settings_model.js`.
- Do not add device-specific behavior to generic helpers. Use a family check
  or a control ID.

### Python

- Standard library plus Solaar's `logitech_receiver`.
- Type hints where they clarify; the codebase is not fully annotated.
- Never call `shell=True`. Build argument lists.
- Use the existing `emit`, `fail`, `write_bytes`, and `ensure_private_dir`
  helpers for JSON output and safe file handling.
- Treat every store as untrusted: bound sizes, reject symlinks, validate
  schemas.
- Hardware access belongs in `mxctl.py` or `lights.py`, not in QML.
- Keep error messages actionable and user-facing; they are displayed in the
  UI.

### Security and packaging

- No writes to `/usr/share/omarchy`.
- No install hooks, symlinks, or automatic sudo.
- No arbitrary shell command execution from actions; use the whitelists.
- Do not add telemetry, network calls, or cloud accounts.
- Keep the plugin self-contained: every runtime file must live next to the
  QML entry points.

## Common extension points

### Add a device family or label

1. Inspect the device's `name`, `codename`, `productId`, and HID++ controls.
2. Update `keyboardFamily` / `keyboardFamilyLabel` or `mouseFamily` /
   `mouseFamilyLabel` in `Model.js`.
3. Add labels or presets in `KEYBOARD_LABELS` / `KEYBOARD_PRESETS` or the
   mouse equivalents.
4. Add a regression check in `test/settings_model.js`.
5. Update `docs/DEVICE-MATRIX.md` and the README supported-device table.
6. Test with the physical device if possible. If not, say so in the PR.

### Add an action command or launcher

1. Add the entry to `OMARCHY_COMMANDS` or `LAUNCH_TARGETS` in
   `mxactions.py`.
2. Keep the value an argument list; never accept a free-form shell string.
3. Add or update a test in `test/test_actions.py`.
4. Update `docs/ACTIONS.md` and the README list.
5. Verify the `omarchy` subcommand exists on the target release. If it is
   version-dependent, gate it and report a clear error.

### Add a setting row

1. Confirm the HID++ setting name the device reports (`mxctl.py discover`).
2. Decide whether it is a hero setting (a dedicated card) or an advanced row.
3. Add a `SETTING_HELP` entry in `Model.js`.
4. Wire the control in `MxSettings.qml` and send a `set` command through
   `Service.writeCmd`.
5. Verify persistence: `save_device_setting` runs in the helper for every
   `set`.
6. Add a test if the formatting or bounds logic is non-trivial.

### Add a language

See [I18N.md](I18N.md).

## Debugging

### Inspect the live snapshot

```sh
python3 - <<'EOF'
import json, os
p = os.path.join(os.environ["XDG_RUNTIME_DIR"], "logicenter", "status.json")
d = json.load(open(p))
print("serving:", d.get("serving"), "installed:", d.get("installed"))
for x in d.get("devices", []):
    print(x.get("id"), x.get("name"), x.get("kind"), x.get("readonly"), len(x.get("settings") or []))
EOF
```

### Watch the helper

```sh
tail -f "$XDG_RUNTIME_DIR/logicenter/status.json"
```

The file is replaced atomically, so use `watch -n1` or the Python snippet if
`tail -f` loses the inode.

### Force a live re-read

```sh
printf '{"op":"refresh"}\n' | python3 mxctl.py write-cmd
```

### Check permissions

```sh
ls -l /dev/hidraw*
getfacl /dev/hidraw* 2>/dev/null
groups
```

The user needs access to the HID++ node (Solaar's udev rules) and to Litra
nodes (the bundled video-group rule).

### Clean runtime state

```sh
python3 mxctl.py cleanup
```

This removes the lock, spool, and runtime directory if no helper is running.
It does not touch user configuration.

## Commit style

Small, focused commits with a conventional prefix:

```text
fix: recognize POP Icon by name
feat: add Litra Beam LX brightness
docs: expand the architecture notes
test: cover per-device restore
```

One behavior change per commit where practical. Documentation and tests can
share a commit with the code they describe.

## Before opening a pull request

- [ ] Tests pass: Python, both Node harnesses.
- [ ] `omarchy plugin validate .` passes.
- [ ] The plugin reloads without QML errors.
- [ ] The change works with no device connected, if it touches the UI.
- [ ] User-visible text is translated or has an English fallback.
- [ ] Docs and `CHANGELOG.md` are updated when behavior changes.
- [ ] No hardware was modified by the test suite.

See [TESTING.md](TESTING.md) and [RELEASE.md](RELEASE.md).
