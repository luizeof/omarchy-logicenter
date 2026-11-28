import io
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import lights


DEVICE = {
    "id": "hidraw9",
    "name": "Litra Glow",
    "type": "glow",
    "serial": "",
    "path": "/dev/hidraw9",
    "hidraw": "hidraw9",
    "on": False,
    "brightness": 20,
    "minBrightness": 20,
    "maxBrightness": 250,
    "temperature": 4000,
    "minTemperature": 2700,
    "maxTemperature": 6500,
    "hasBack": False,
    "backOn": None,
    "backBrightness": None,
    "accessible": False,
    "error": "",
}


class FakeHandle:
    def __init__(self, responses=None):
        self.responses = list(responses or [])
        self.writes = []

    def write(self, data):
        self.writes.append(data)

    def read(self):
        if not self.responses:
            raise TimeoutError("no response")
        return self.responses.pop(0)

    def __enter__(self):
        return self

    def __exit__(self, *_exc):
        return False


def response(*bytes_after_header):
    data = bytearray(20)
    data[4:4 + len(bytes_after_header)] = bytes(bytes_after_header)
    return bytes(data)


class ProtocolTests(unittest.TestCase):
    def test_report_layout_for_glow_and_beam_lx(self):
        glow = lights.make_report("glow", 0x1C, b"\x01")
        self.assertEqual(glow[:6], bytes([0x11, 0xFF, 0x04, 0x1C, 0x01, 0x00]))
        self.assertEqual(len(glow), 20)
        lx = lights.make_report("beam_lx", 0x9C, (4000).to_bytes(2, "big"))
        self.assertEqual(lx[:6], bytes([0x11, 0xFF, 0x06, 0x9C, 0x0F, 0xA0]))

    def test_parse_hid_id(self):
        self.assertEqual(lights.parse_hid_id("HID_ID=0003:0000046D:0000C900\n"), (0x046D, 0xC900))
        self.assertIsNone(lights.parse_hid_id("HID_ID=bad\n"))

    def test_discovery_reads_sysfs(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            device = root / "hidraw3" / "device"
            device.mkdir(parents=True)
            (device / "uevent").write_text(
                "HID_ID=0003:0000046D:0000C900\nHID_NAME=Logitech Litra Glow\nHID_UNIQ=GLOW-1\n"
            )
            other = root / "hidraw4" / "device"
            other.mkdir(parents=True)
            (other / "uevent").write_text("HID_ID=0003:0000046D:0000B042\n")
            found = lights.scan_devices(root)
        self.assertEqual(len(found), 1)
        self.assertEqual(found[0]["id"], "GLOW-1")
        self.assertEqual(found[0]["name"], "Litra Glow")
        self.assertEqual(found[0]["type"], "glow")
        self.assertEqual(found[0]["minBrightness"], 20)
        self.assertEqual(found[0]["maxBrightness"], 250)

    def test_probe_reads_power_brightness_temperature(self):
        device = dict(DEVICE)
        handle = FakeHandle([response(1), response(0, 150), response(0x0F, 0xA0)])
        with patch.object(lights, "open_device", return_value=handle):
            lights.probe(device)
        self.assertTrue(device["on"])
        self.assertEqual(device["brightness"], 150)
        self.assertEqual(device["temperature"], 4000)
        self.assertTrue(device["accessible"])

    def test_permission_denied_lists_the_device_with_help(self):
        device = dict(DEVICE)
        with patch.object(lights, "scan_devices", return_value=[device]), \
                patch.object(lights, "open_device", side_effect=PermissionError):
            result = lights.list_lights()
        self.assertTrue(result["ok"])
        self.assertFalse(result["accessible"])
        self.assertEqual(len(result["devices"]), 1)
        self.assertIn("udev", result["message"])

    def test_set_light_writes_power_brightness_and_temperature(self):
        device = dict(DEVICE)
        handle = FakeHandle()
        args = SimpleNamespace(id="hidraw9", on=True, off=False, brightness_percent=50, temperature=4500)
        with patch.object(lights, "scan_devices", return_value=[device]), \
                patch.object(lights, "open_device", return_value=handle):
            result = lights.set_light(args)
        self.assertTrue(result["ok"])
        self.assertEqual(result["changed"], ["on", "brightness", "temperature"])
        self.assertEqual([w[:4] for w in handle.writes], [
            bytes([0x11, 0xFF, 0x04, 0x1C]),
            bytes([0x11, 0xFF, 0x04, 0x4C]),
            bytes([0x11, 0xFF, 0x04, 0x9C]),
        ])
        self.assertEqual(int.from_bytes(handle.writes[1][4:6], "big"), 135)
        self.assertEqual(int.from_bytes(handle.writes[2][4:6], "big"), 4500)

    def test_invalid_values_are_rejected(self):
        device = dict(DEVICE)
        for args in (
            SimpleNamespace(id="hidraw9", on=True, off=True, brightness_percent=None, temperature=None),
            SimpleNamespace(id="hidraw9", on=False, off=False, brightness_percent=101, temperature=None),
            SimpleNamespace(id="hidraw9", on=False, off=False, brightness_percent=None, temperature=4550),
        ):
            with self.subTest(args=args), redirect_stdout(io.StringIO()), \
                    patch.object(lights, "scan_devices", return_value=[device]), \
                    patch.object(lights, "open_device", return_value=FakeHandle()):
                with self.assertRaises(SystemExit):
                    lights.set_light(args)


if __name__ == "__main__":
    unittest.main()
