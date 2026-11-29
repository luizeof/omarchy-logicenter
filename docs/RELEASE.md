# Release

A release is a version bump, a changelog entry, a validation run, a commit, a
tag, and GitHub release notes. It is intentionally small and repeatable.

## Versioning

Use semantic versioning:

| Change | Example |
| --- | --- |
| Bug fix, label fix, docs-only behavior correction | `0.4.2` → `0.4.3` |
| New feature, new device family, new page | `0.4.x` → `0.5.0` |
| Breaking plugin/storage change | `0.x` → `1.0.0` |

While the project is pre-1.0, small feature releases can bump the minor
number. Storage format changes require a migration or a version bump in the
store.

The version appears in three places and must match:

1. `manifest.json` → `version`
2. `CHANGELOG.md` → the release heading
3. The Git tag → `vX.Y.Z`

## Changelog format

`CHANGELOG.md` is newest-first:

```markdown
## [0.4.3] - 2026-11-29

### Fixed

- What changed and why it matters to a user.

### Changed

- Behavior or UI change.

### Added

- New capability.
```

Keep entries user-facing. Mention the device or control when it matters.
Link the release at the bottom if the file uses link references.

## Release procedure

### 1. Start clean

```sh
cd ~/Work/logicenter
git status --short
git pull --ff-only origin main
```

The working tree should be clean before the version commit.

### 2. Bump the version

```sh
python3 - <<'EOF'
import json
p = "manifest.json"
d = json.load(open(p))
d["version"] = "0.4.3"
open(p, "w").write(json.dumps(d, indent=2) + "\n")
EOF
```

### 3. Write the changelog entry

Add the new section above the previous release. Date it in `YYYY-MM-DD`.

### 4. Run the full checks

```sh
python3 -m unittest discover -s test -v
node test/settings_model.js
node test/plain_hid_text.js
omarchy plugin validate .
```

Optionally inspect the helper against real hardware:

```sh
python3 mxctl.py discover | python3 -m json.tool
python3 lights.py list | python3 -m json.tool
```

### 5. Commit and tag

```sh
git add manifest.json CHANGELOG.md
git -c user.name="Luiz Eduardo" -c user.email="luizeof@gmail.com" \
  commit -m "docs: release 0.4.3"
git push origin main
git tag -a v0.4.3 -m "LogiCenter 0.4.3"
git push origin v0.4.3
```

Use small, separate commits for the code and the release notes when the code
change is substantial. The tag should point at the release commit.

### 6. Publish GitHub release notes

```sh
cat > /tmp/opencode/logicenter-release-043.md <<'EOF'
# LogiCenter 0.4.3

Short summary.

## Fixed

- ...

## Install / update

```sh
omarchy plugin update io.github.luizeof.logicenter
```

**Full changelog:** [CHANGELOG.md](https://github.com/luizeof/omarchy-logicenter/blob/main/CHANGELOG.md)
EOF

gh release create v0.4.3 \
  --repo luizeof/omarchy-logicenter \
  --title "LogiCenter 0.4.3" \
  --notes-file /tmp/opencode/logicenter-release-043.md
```

Use a fenced block carefully inside the heredoc; the example above nests
fences. If your shell has trouble, write the notes file with an editor.

### 7. Update the installed plugin

```sh
cd ~/.config/omarchy/plugins/io.github.luizeof.logicenter
git fetch origin
git reset --hard origin/main
git log --oneline -1
omarchy-shell shell reloadPlugins
```

`omarchy plugin update io.github.luizeof.logicenter` is the user-facing
command. The reset is for a development machine where the checkout is
Git-managed and may have local changes.

### 8. Verify

- [ ] CI is green on the release commit.
- [ ] The release page exists and links the changelog.
- [ ] The installed plugin reports the new version.
- [ ] The shell reloads with no QML errors.
- [ ] The bar icon, left/right/middle click, and settings window work.
- [ ] A device setting write persists.
- [ ] Litra works if hardware is available.
- [ ] `git status` is clean and `main` matches `origin/main`.

Check CI:

```sh
gh run list --repo luizeof/omarchy-logicenter --limit 1
```

## Hotfix

For a single urgent fix:

1. Branch from `main`.
2. Fix and add a regression test.
3. Bump the patch version.
4. Add a `### Fixed` entry.
5. Run the checks.
6. Commit, push, tag, release.

Do not rewrite a published tag. Publish a new patch version instead.

## Rollback

If a release is broken:

- Revert the offending commit on `main` with a normal revert commit.
- Bump the patch version.
- Publish a new release that explains the rollback.
- Do **not** delete the broken tag or release; users may have installed it.

For the installed checkout, reset to the previous tag:

```sh
git fetch --tags
git reset --hard v0.4.2
omarchy-shell shell reloadPlugins
```

## Release notes style

- Lead with the user-visible change.
- Use `### Fixed`, `### Changed`, `### Added` sections.
- Mention the device/control when relevant.
- State when hardware was not physically tested.
- Include the update command.
- Link the full changelog.

## Pre-release checklist

- [ ] `manifest.json` version matches the tag.
- [ ] `CHANGELOG.md` has the dated entry.
- [ ] Tests pass locally.
- [ ] `omarchy plugin validate .` passes.
- [ ] CI is green.
- [ ] README and device matrix are current.
- [ ] No secrets, serial numbers, or local paths in the diff.
- [ ] The installed plugin is updated and reloaded.
- [ ] The release notes are accurate about tested hardware.

See [PUBLISHING.md](PUBLISHING.md) for the marketplace and repository rules.
