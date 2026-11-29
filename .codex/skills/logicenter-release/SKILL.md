---
name: logicenter-release
description: Validate and publish a LogiCenter release, including manifest/changelog version bump, tests, plugin validation, tag, GitHub release, installed plugin update, and marketplace consistency. Use when asked to ship, tag, release, or update the installed plugin.
---

# Release and publishing

Use this skill to ship a version of LogiCenter.

## Before you start

```sh
cd ~/Work/logicenter
git status --short
git pull --ff-only origin main
```

The tree should be clean.

## Version

Semantic version, pre-1.0:

- fix/docs correction → patch (`0.4.2` → `0.4.3`)
- feature/new family/page → minor (`0.4.x` → `0.5.0`)
- storage/breaking change → major or an explicit migration

Must match in three places:

1. `manifest.json` → `version`
2. `CHANGELOG.md` → `## [X.Y.Z] - YYYY-MM-DD`
3. Git tag → `vX.Y.Z`

## Checks

```sh
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
omarchy plugin validate .
```

Optionally on hardware:

```sh
python3 mxctl.py discover | python3 -m json.tool
python3 lights.py list | python3 -m json.tool
```

## Commit, tag, publish

```sh
git add -A
git commit -m "docs: release X.Y.Z"
git push origin main
git tag -a vX.Y.Z -m "LogiCenter X.Y.Z"
git push origin vX.Y.Z
```

Create notes with `gh release create vX.Y.Z --repo luizeof/omarchy-logicenter
--title "LogiCenter X.Y.Z" --notes-file <file>`.

Notes should lead with the user-visible change, use `### Fixed` / `### Changed`
/ `### Added`, include the update command, and link `CHANGELOG.md`.

## Update the installed plugin

```sh
cd ~/.config/omarchy/plugins/io.github.luizeof.logicenter
git fetch origin
git reset --hard origin/main
git log --oneline -1
omarchy-shell shell reloadPlugins
```

User-facing command: `omarchy plugin update io.github.luizeof.logicenter`.

## Verify

```sh
gh run list --repo luizeof/omarchy-logicenter --limit 1
```

- [ ] CI green on the release commit.
- [ ] Release page exists.
- [ ] Installed plugin shows the new version.
- [ ] Shell reloads without QML errors.
- [ ] Bar left/right/middle click works.
- [ ] A setting write persists.
- [ ] Litra works if hardware is available.
- [ ] `main` matches `origin/main`; tree clean.

## Publishing rules

- `omarchy plugin validate .` must pass.
- No symlinks, install hooks, automatic sudo, or writes to
  `/usr/share/omarchy`.
- Keep the plugin id `io.github.luizeof.logicenter` stable.
- Keep upstream MX Control credit in NOTICE, README, sidebar.
- Marketplace: <https://github.com/omacom/omarchy-plugin-marketplace/issues/16172>
- Update README/device matrix/screenshots when behavior changes.

## Rollback

Revert on `main`, bump patch, publish a new release. Do not rewrite a
published tag.

Full detail: `docs/RELEASE.md` and `docs/PUBLISHING.md`.
