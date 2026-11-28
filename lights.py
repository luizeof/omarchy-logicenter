#!/usr/bin/env python3
"""Internal Logitech Litra driver for LogiCenter.

The Litra Glow/Beam/Beam LX use a small USB HID protocol that is separate from
HID++. This module speaks that protocol directly through /dev/hidraw, using
only the Python standard library. The report layout follows the open-source
litra-rs project (MIT) by Tim Rogers:
https://github.com/timrogers/litra-rs

The helper is deliberately small: discovery, power, brightness (percentage),
and color temperature (Kelvin). It never runs a shell command.
"""
from __future__ import annotations

import argparse
import json
import os
import select
import sys
from pathlib import Path

REPORT_LEN = 20
READ_TIMEOUT = 1.5
VENDOR_ID = 0x046D
PRODUCTS = {
    0xC900: ("glow", "Litra Glow", 20, 250),
    0xC901: ("beam", "Litra Beam", 30, 400),
    0xB901: ("beam", "Litra Beam", 30, 400),
    0xC903: ("beam_lx", "Litra Beam LX", 30, 400),
}
MIN_TEMPERATURE = 2700
MAX_TEMPERATURE = 6500


def emit(payload: dict, code: int = 0) -> None:
    sys.stdout.write(json.dumps(payload, ensure_ascii=False) + "\n")
    raise SystemExit(code)


def fail(message: str, **extra) -> None:
    emit({"ok": False, "error": str(message), **extra}, 1)


def parse_hid_id(text: str) -> tuple[int, int] | None:
    """Parse HID_ID=0003:0000046D:0000C900 into (vendor, product)."""
    for line in text.splitlines():
        if not line.startswith("HID_ID="):
            continue
        parts = line.split("=", 1)[1].split(":")
        if len(parts) != 3:
            return None
        try:
            return int(parts[1], 16) & 0xFFFF, int(parts[2], 16) & 0xFFFF
        except ValueError:
            return None
    return None


def uevent_value(text: str, key: str) -> str:
    prefix = key + "="
    for line in text.splitlines():
        if line.startswith(prefix):
            return line[len(prefix):].strip()
    return ""


def scan_devices(root: Path = Path("/sys/class/hidraw")) -> list[dict]:
    devices = []
    if not root.is_dir():
        return devices
    for entry in sorted(root.glob("hidraw*")):
        try:
            uevent = (entry / "device" / "uevent").read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        ids = parse_hid_id(uevent)
        if not ids or ids[0] != VENDOR_ID or ids[1] not in PRODUCTS:
            continue
        kind, name, minimum, maximum = PRODUCTS[ids[1]]
        serial = uevent_value(uevent, "HID_UNIQ")
        path = "/dev/" + entry.name
        devices.append({
            "id": serial or entry.name,
            "name": name,
            "type": kind,
            "serial": serial,
            "path": path,
            "hidraw": entry.name,
            "on": False,
            "brightness": minimum,
            "minBrightness": minimum,
            "maxBrightness": maximum,
            "temperature": 4000,
            "minTemperature": MIN_TEMPERATURE,
            "maxTemperature": MAX_TEMPERATURE,
            "hasBack": kind == "beam_lx",
            "backOn": None,
            "backBrightness": None,
            "accessible": False,
            "error": "",
        })
    return devices


def make_report(kind: str, command: int, payload: bytes = b"") -> bytes:
    sub = 0x06 if kind == "beam_lx" else 0x04
    data = bytearray(REPORT_LEN)
    data[0] = 0x11
    data[1] = 0xFF
    data[2] = sub
    data[3] = command
    data[4:4 + len(payload)] = payload
    return bytes(data)


class LitraHandle:
    def __init__(self, path: str):
        self.file = open(path, "r+b", buffering=0)
        self.fd = self.file.fileno()

    def write(self, report: bytes) -> None:
        os.write(self.fd, report)

    def read(self) -> bytes:
        ready, _, _ = select.select([self.fd], [], [], READ_TIMEOUT)
        if not ready:
            raise TimeoutError("Litra did not answer")
        data = os.read(self.fd, REPORT_LEN)
        if len(data) < 6:
            raise OSError("short Litra response")
        return data

    def close(self) -> None:
        self.file.close()

    def __enter__(self):
        return self

    def __exit__(self, *_exc):
        self.close()


def open_device(device: dict) -> LitraHandle:
    return LitraHandle(device["path"])


def read_on(handle: LitraHandle, kind: str) -> bool:
    handle.write(make_report(kind, 0x01))
    return handle.read()[4] == 1


def read_brightness(handle: LitraHandle, kind: str) -> int:
    handle.write(make_report(kind, 0x31))
    data = handle.read()
    return data[4] * 256 + data[5]


def read_temperature(handle: LitraHandle, kind: str) -> int:
    handle.write(make_report(kind, 0x81))
    data = handle.read()
    return data[4] * 256 + data[5]


def probe(device: dict) -> None:
    with open_device(device) as handle:
        device["on"] = read_on(handle, device["type"])
        if device["on"]:
            try:
                device["brightness"] = read_brightness(handle, device["type"])
                device["temperature"] = read_temperature(handle, device["type"])
            except (TimeoutError, OSError):
                # Older Glow firmware can ignore queries while the light is
                # transitioning; keep the last known values instead of failing
                # the whole discovery.
                pass
    device["accessible"] = True
    device["error"] = ""


def list_lights() -> dict:
    devices = scan_devices()
    accessible = 0
    for device in devices:
        try:
            probe(device)
            accessible += 1
        except PermissionError:
            device["error"] = (
                "Permission denied for " + device["path"] + ". "
                "Install the bundled udev rules and reconnect the light."
            )
        except Exception as exc:  # noqa: BLE001 - report the device-specific failure
            device["error"] = str(exc)
    if not devices:
        message = "No Logitech Litra lights found. Connect a Litra Glow, Beam, or Beam LX via USB."
    elif accessible == 0:
        message = "Litra found but /dev/hidraw access was denied. Install the bundled udev rules and reconnect the light."
    else:
        message = ""
    return {
        "ok": True,
        "installed": True,
        # No connected light is not a permission problem. Only report
        # accessible=false when a light exists but cannot be opened.
        "accessible": accessible > 0 or not devices,
        "devices": devices,
        "message": message,
    }


def find_device(ident: str) -> dict:
    for device in scan_devices():
        if str(device["id"]) == str(ident) or str(device["path"]) == str(ident):
            return device
    fail(f"Litra device not found: {ident}")


def percent_to_lumens(device: dict, percentage: int) -> int:
    low, high = device["minBrightness"], device["maxBrightness"]
    if percentage <= 0:
        return low
    if percentage >= 100:
        return high
    return low + round((high - low) * percentage / 100)


def set_light(args: argparse.Namespace) -> dict:
    device = find_device(args.id)
    try:
        with open_device(device) as handle:
            changed = []
            if args.on and args.off:
                fail("Choose --on or --off, not both")
            if args.on or args.off:
                handle.write(make_report(device["type"], 0x1C, bytes([1 if args.on else 0])))
                changed.append("on" if args.on else "off")
            if args.brightness_percent is not None:
                value = int(args.brightness_percent)
                if not 0 <= value <= 100:
                    fail("Brightness percentage must be between 0 and 100")
                lumens = percent_to_lumens(device, value)
                handle.write(make_report(device["type"], 0x4C, lumens.to_bytes(2, "big")))
                changed.append("brightness")
            if args.temperature is not None:
                value = int(args.temperature)
                valid = device["minTemperature"] <= value <= device["maxTemperature"] and value % 100 == 0
                if not valid:
                    fail(
                        f"Temperature must be a multiple of 100 between "
                        f"{device['minTemperature']} and {device['maxTemperature']} K"
                    )
                handle.write(make_report(device["type"], 0x9C, value.to_bytes(2, "big")))
                changed.append("temperature")
            if not changed:
                fail("Nothing to change")
    except PermissionError:
        fail(
            "Permission denied for " + device["path"] + ". "
            "Install the bundled udev rules, add your user to the video group, and reconnect the light."
        )
    except TimeoutError:
        fail("The Litra light did not answer")
    return {"ok": True, "id": device["id"], "changed": changed}


def rules_path() -> Path:
    return Path(__file__).resolve().parent / "99-logicenter-litra.rules"


def main() -> None:
    parser = argparse.ArgumentParser(description="LogiCenter Litra driver")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="List connected Litra devices as JSON")
    sub.add_parser("rules-path", help="Print the bundled udev rules path")
    set_parser = sub.add_parser("set", help="Change a Litra device")
    set_parser.add_argument("--id", required=True)
    set_parser.add_argument("--on", action="store_true")
    set_parser.add_argument("--off", action="store_true")
    set_parser.add_argument("--brightness-percent", type=int)
    set_parser.add_argument("--temperature", type=int)
    args = parser.parse_args()
    if args.command == "list":
        emit(list_lights())
    if args.command == "rules-path":
        emit({"ok": True, "path": str(rules_path())})
    if args.command == "set":
        emit(set_light(args))
    fail(f"unknown command: {args.command}")


if __name__ == "__main__":
    main()
