# Security

LogiCenter runs inside the long-lived `omarchy-shell` (Quickshell) process as
your user. It has the same filesystem and process access as your account.

## Reporting a vulnerability

Please do not open a public issue for an undisclosed vulnerability. Use
GitHub's private vulnerability reporting:

https://github.com/luizeof/omarchy-logicenter/security/advisories/new

Include the affected version, steps to reproduce, impact, and any suggested
fix. You will get an acknowledgement as soon as possible.

## Scope

In scope:

- The QML plugin, `mxctl.py`, `mxactions.py`, `mxpointer.py`, and the install
  instructions.
- HID++ command construction, action validation, runtime file handling, and
  process execution.

Out of scope:

- Solaar, Quickshell, Omarchy, or Logitech firmware vulnerabilities. Report
  those upstream.
- Physical access to an unlocked machine.

## Design notes

- Actions and launchers come from fixed whitelists; arbitrary shell commands
  are not accepted.
- The helper runs as the user and never writes to `/usr/share/omarchy`.
- Package installation and udev reloads are always user-initiated through a
  visible terminal; there are no install hooks or silent sudo calls.
- Runtime files live in a private `0700` directory under
  `$XDG_RUNTIME_DIR/logicenter`.
