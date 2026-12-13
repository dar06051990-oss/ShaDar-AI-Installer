import base64
import importlib.util
import json
import re
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
bat = (ROOT / "ShaDar_AI_Installer_v0.2.17.bat").read_text(encoding="utf-8-sig")
part = bat.split("function Convert-MaintForgeSettings($entry){", 1)[1]
payload = base64.b64decode(re.search(r"\$source64='([^']+)'", part)[1]).decode("utf-8")
assert payload == (ROOT / "tests" / "forge_migration_payload.py").read_text(encoding="utf-8")
ns = {"__name__": "migration_test"}
exec(compile(payload, "migration_payload", "exec"), ns)

class MigrationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "modules").mkdir()
        (self.root / "modules" / "launch_utils.py").write_text('VERSION_UID: str = "PRESET+TORCH215"\n')
        (self.root / "modules" / "shared_options.py").write_text(
            'opts = {"quicksettings_accordion": OptionInfo("Off","x",gr.Radio,{"choices":("Off","Closed","Opened")}).needs_reload_ui(), "temp_dir": OptionInfo(util.truncate_path(os.path.join(data_path,"tmp")),"x"), "outdir_samples": OptionInfo("","x"), "other": OptionInfo(12,"x")}\n')
        (self.root / "modules" / "paths_internal.py").write_text('default_output_dir = os.path.join(data_path, "output")\n')
        self.config = self.root / "config.json"

    def set_cfg(self, data):
        self.config.write_text(json.dumps(data), encoding="utf-8")

    def get_cfg(self):
        return json.loads(self.config.read_text(encoding="utf-8"))

    def test_preview_then_apply_idempotent(self):
        initial = {"VERSION_UID":"PRESET+TORCH215","quicksettings_accordion":False,"temp_dir":"tmp","outdir_samples":"output/custom","extension_config":{"keep":True},"other":"unknown"}
        self.set_cfg(initial)
        self.assertEqual(ns["migrate"](self.root), "SHADAR_MIGRATION_PLAN")
        self.assertEqual(self.get_cfg(), initial)
        self.assertFalse((self.root / "tmp").exists())
        self.assertEqual(ns["migrate"](self.root, True), "SHADAR_MIGRATION_OK")
        self.assertEqual(self.get_cfg(), dict(initial, quicksettings_accordion="Off"))
        self.assertTrue((self.root / "tmp").is_dir())
        self.assertTrue((self.root / "output" / "custom").is_dir())
        self.assertEqual(ns["migrate"](self.root, True), "SHADAR_MIGRATION_SKIP")

    def test_old_schema_and_unknown_uid(self):
        (self.root / "modules" / "shared_options.py").write_text('opts = {"quicksettings_accordion": OptionInfo(False,"x"),"temp_dir":OptionInfo("","x")}\n')
        self.set_cfg({"VERSION_UID":"UNKNOWN","quicksettings_accordion":"Opened","temp_dir":""})
        ns["migrate"](self.root, True)
        self.assertEqual(self.get_cfg()["VERSION_UID"], "UNKNOWN")
        self.assertIs(self.get_cfg()["quicksettings_accordion"], True)
        self.assertFalse((self.root / "tmp").exists())

    def test_external_missing_path_preserved(self):
        external = self.root.parent / (self.root.name + "-external")
        self.set_cfg({"VERSION_UID":"PRESET+TORCH215","temp_dir":str(external)})
        ns["migrate"](self.root, True)
        self.assertFalse(external.exists())
        self.assertEqual(self.get_cfg()["temp_dir"], str(external))

    def test_missing_default_tmp(self):
        self.set_cfg({"VERSION_UID":"PRESET+TORCH215","quicksettings_accordion":True})
        ns["migrate"](self.root, True)
        self.assertTrue((self.root / "tmp").is_dir())
        self.assertEqual(self.get_cfg()["quicksettings_accordion"], "Closed")

    def test_legacy_preset_migration(self):
        p = self.root / "presets"
        p.mkdir()
        record = {"name":"MOSS","arch":"moss","t2i":{"sampler":"Euler","scheduler":"Simple","step":8,"cfg":1,"width":512,"height":512,"batch_size":1},"hr":{"sampler":"Euler","scheduler":"Simple","step":8,"cfg":1,"width":512,"height":512,"batch_size":1},"i2i":{"sampler":"Euler","scheduler":"Simple","step":8,"cfg":1,"width":512,"height":512,"batch_size":1}}
        (p / "builtin.json").write_text(json.dumps([record]))
        self.set_cfg({"VERSION_UID":"PY313","forge_preset":"moss","moss_t2i_step":12,"quicksettings_accordion":False,"forge_aimdo_experimental":True})
        self.assertEqual(ns["migrate"](self.root, True), "SHADAR_MIGRATION_OK")
        cfg = self.get_cfg()
        self.assertEqual(cfg["VERSION_UID"], "PRESET+TORCH215")
        self.assertEqual(cfg["quicksettings_accordion"], "Off")
        self.assertEqual(cfg["forge_preset"], "MOSS")
        self.assertTrue(cfg["forge_aimdo_experimental"])
        self.assertEqual(json.loads((p / "overrides.json").read_text())["moss"]["t2i"]["step"], 12)

if __name__ == "__main__":
    unittest.main()
