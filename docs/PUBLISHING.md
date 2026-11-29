# Publishing

This page covers the Omarchy third-party plugin contract, validation, the
marketplace listing, and the repository metadata that users see.

The project is published as an independent repository, not as a patch to
upstream MX Control:

- Repository: <https://github.com/luizeof/omarchy-logicenter>
- Plugin id: `io.github.luizeof.logicenter`
- License: GPL-2.0-or-later
- Upstream: <https://github.com/zachwilke/omarchy-mxcontrol>

## Omarchy plugin rules

LogiCenter follows the third-party plugin contract:

- `manifest.json` with `schemaVersion: 1`, `id`, `name`, `version`, `kinds`,
  and `entryPoints`.
- A public repository with source and a README.
- `omarchy plugin validate .` passes.
- No symlinks in the plugin directory.
- No install hooks and no automatic `sudo`.
- No writes to `/usr/share/omarchy`.
- The plugin is self-contained; runtime files live beside the entry points.
- Unsupported or dangerous behavior is documented.
- The repository is cloneable and the default branch is `main`.

### Manifest checklist

```json
{
  "schemaVersion": 1,
  "id": "io.github.luizeof.logicenter",
  "name": "LogiCenter",
  "version": "0.4.2",
  "author": "Luiz Eduardo de Oliveira Fonseca",
  "license": "GPL-2.0-or-later",
  "homepage": "https://github.com/luizeof/omarchy-logicenter",
  "repository": "https://github.com/luizeof/omarchy-logicenter.git",
  "kinds": ["bar-widget", "panel", "service"],
  "entryPoints": {
    "barWidget": "BarWidget.qml",
    "panel": "MxSettings.qml",
    "service": "Service.qml"
  }
}
```

- `version` must match the release tag and `CHANGELOG.md`.
- `entryPoints` must exist and be valid QML.
- `barWidget.schema` keys must match the settings the QML reads.
- Dependencies must state which are required and which are optional.
  `Solaar` is optional in the manifest because the plugin can show a
  Bluetooth battery overlay and Litra without it; HID++ settings are
  feature-gated and the UI explains the dependency.

### Validate

```sh
omarchy plugin validate .
```

Run it from the repository root. It checks the manifest, entry points, file
layout, and plugin rules. It must pass before a push that changes the plugin
layout or manifest.

Also install from a clean clone and verify:

```sh
omarchy plugin add https://github.com/luizeof/omarchy-logicenter.git
omarchy plugin enable io.github.luizeof.logicenter
omarchy-shell shell reloadPlugins
```

## Marketplace listing

The Omarchy plugin marketplace is a community index. The submission is a
GitHub issue in `omacom/omarchy-plugin-marketplace` with the repository URL,
plugin id, description, categories, and a screenshot.

Current submission:
<https://github.com/omacom/omarchy-plugin-marketplace/issues/16172>

When updating the listing:

- Keep the plugin id stable.
- Link the latest release, not a moving branch.
- Use a square icon and a screenshot that shows the actual UI.
- State the Solaar requirement and the Litra hardware support honestly.
- Mention that the project is independent and not affiliated with Logitech.
- Credit upstream MX Control.

## Repository metadata

Recommended GitHub settings:

| Field | Value |
| --- | --- |
| Description | A beautiful, keyboard-first control center for Logitech MX mice and keyboards on Omarchy. |
| Topics | `omarchy`, `quickshell`, `logitech`, `hidpp`, `solaar`, `mx-master`, `mx-keys`, `litra` |
| License | GPL-2.0-or-later |
| Default branch | `main` |
| Releases | Tagged `vX.Y.Z` with notes |
| Issues | Enabled |
| Discussions | Optional |
| Security advisories | Enabled |

Add a social preview image and keep `preview.png` current.

## Licensing and attribution

- Keep the original copyright notice and the fork's copyright.
- `LICENSE` is GPL-2.0-or-later.
- `NOTICE` credits MX Control by Zach Wilke.
- The README has a visible **Credits** section.
- The sidebar says “Built on MX Control by Zach Wilke”.
- Litra protocol attribution: `litra-rs` by Tim Rogers (MIT), noted in
  `lights.py` and `docs/LITRA.md`.

Do not remove upstream attribution when rebranding.

## Security posture

- No telemetry, accounts, or network calls.
- Actions use fixed whitelists; no arbitrary shell execution.
- Package installs and udev reloads are user-initiated.
- Runtime files are private (`0700`).
- Stores reject symlinks and oversized files.
- `SECURITY.md` explains private reporting.

## CI

`.github/workflows/test.yml` runs on every push and pull request:

- Python unit tests.
- `Model.js` checks.
- `plain_hid_text.js` checks.

Keep CI green. A release tag should point at a commit with a green run.

## Pre-publication checklist

- [ ] `manifest.json` version is correct.
- [ ] `CHANGELOG.md` has the release entry.
- [ ] `README.md` supported devices are accurate.
- [ ] `docs/DEVICE-MATRIX.md` is current.
- [ ] `omarchy plugin validate .` passes.
- [ ] Python and Node tests pass.
- [ ] CI is green on `main`.
- [ ] A clean clone installs and loads.
- [ ] No symlinks or build artifacts are committed.
- [ ] License and NOTICE are present.
- [ ] Screenshots match the current UI.
- [ ] The marketplace issue is updated if the listing changed.

See [RELEASE.md](RELEASE.md) for the version/tag procedure.
