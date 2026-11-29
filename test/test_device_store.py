import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import mxctl


def device(unit="U1", serial="MAC1", name="MX Master 4", path="/dev/hidraw1"):
    return SimpleNamespace(unitId=unit, serial=serial, name=name, path=path)


class DeviceStoreTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.env = patch.dict("os.environ", {"XDG_CONFIG_HOME": self.temp.name})
        self.env.start()
        self.addCleanup(self.env.stop)

    def test_unit_id_is_the_canonical_identity(self):
        self.assertEqual(mxctl.device_id(device()), "U1")
        self.assertEqual(mxctl.device_id(device(unit="", serial="MAC1")), "MAC1")

    def test_save_and_load_per_device_settings(self):
        dev = device()
        mxctl.save_device_setting(dev, "dpi", None, 2100)
        mxctl.save_device_setting(dev, "reprogrammable-keys", "82", 83)
        data = mxctl.load_device_settings()
        self.assertEqual(data["devices"]["U1"]["name"], "MX Master 4")
        self.assertEqual(data["devices"]["U1"]["settings"]["dpi"], 2100)
        self.assertEqual(data["devices"]["U1"]["settings"]["reprogrammable-keys:82"], 83)

    def test_alias_entry_migrates_to_unit_id(self):
        data = {"version": 1, "devices": {"MAC1": {"name": "old", "settings": {"dpi": 800}, "updated": 0}}}
        mxctl.write_device_settings(data)
        mxctl.save_device_setting(device(), "dpi", None, 1600)
        data = mxctl.load_device_settings()
        self.assertIn("U1", data["devices"])
        self.assertNotIn("MAC1", data["devices"])
        self.assertEqual(data["devices"]["U1"]["settings"]["dpi"], 1600)

    def test_restore_applies_saved_settings_and_skips_divert_keys(self):
        dev = device()
        mxctl.write_device_settings({
            "version": 1,
            "devices": {
                "U1": {
                    "name": "MX Master 4",
                    "settings": {"dpi": 2100, "divert-keys:82": 1, "reprogrammable-keys:82": 83},
                    "updated": 0,
                }
            },
        })
        mods = {
            "configuration": SimpleNamespace(attach_to=Mock()),
            "settings_templates": SimpleNamespace(check_feature_settings=Mock()),
        }
        sentinel = SimpleNamespace(name="x")
        with patch.object(mxctl, "find_setting", return_value=sentinel), \
                patch.object(mxctl, "apply_setting") as apply:
            restored = mxctl.restore_device_settings(mods, dev)
        self.assertEqual(restored, 2)
        self.assertEqual(apply.call_count, 2)
        keys = [call.args[1] for call in apply.call_args_list]
        self.assertEqual(keys, [None, "82"])


if __name__ == "__main__":
    unittest.main()
