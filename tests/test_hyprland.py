import pathlib
import runpy
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
module = runpy.run_path(str(ROOT / "scripts" / "configure-hyprland.py"))


class HyprlandIntegrationTests(unittest.TestCase):
    def test_lua_uses_official_autostart_api(self):
        from pathlib import Path
        source = module["build_main"]("hl.config({})\n", True,
                                      Path("/tmp/kyrina_animations.lua"),
                                      Path("/home/user/.local/share/kyrina/switch-shell.py"))
        self.assertIn('hl.on("hyprland.start", function()', source)
        self.assertIn("hl.exec_cmd(", source)
        self.assertNotIn("hl.exec_once(", source)
        self.assertIn('require("kyrina_animations")', source)

    def test_reapplying_does_not_duplicate_entries(self):
        from pathlib import Path
        for lua in (True, False):
            suffix = ".lua" if lua else ".conf"
            path = Path("/tmp/kyrina_animations" + suffix)
            launcher = Path("/home/user/.local/share/kyrina/switch-shell.py")
            first = module["build_main"]("original_setting\n", lua, path, launcher)
            second = module["build_main"](first, lua, path, launcher)
            self.assertEqual(first, second)

    def test_old_kyrina_startup_removed_not_other_panels(self):
        from pathlib import Path
        initial = "exec-once = waybar\nexec-once = qs -c kyrina-052\n"
        result = module["build_main"](initial, False,
                 Path("/tmp/kyrina-animations.conf"),
                 Path("/home/user/.local/share/kyrina/switch-shell.py"))
        self.assertIn("exec-once = waybar", result)
        self.assertNotIn("exec-once = qs -c kyrina-052", result)

    def test_old_python_kyrina_startup_deduplicated(self):
        from pathlib import Path
        launcher = Path("/home/user/.local/share/kyrina/switch-shell.py")
        initial = ("exec-once = waybar\\n"
                   "exec-once = python3 /home/user/.local/share/kyrina/switch-shell.py\\n")
        result = module["build_main"](initial, False,
                 Path("/tmp/kyrina-animations.conf"), launcher)
        self.assertEqual(result.count("exec-once = python3 "), 1)
        self.assertIn("exec-once = waybar", result)

    def test_legacy_namespace_syntax_versions(self):
        old = module["fragment_text"](False, (0, 52))
        current = module["fragment_text"](False, (0, 54))
        self.assertIn("layerrule = animation slide top, ^kyrina-.*$", old)
        self.assertIn("match:namespace ^kyrina-.*$", current)

    def test_lua_rules(self):
        rules = module["fragment_text"](True, (0, 57))
        self.assertIn('style = "slide top"', rules)
        self.assertIn('namespace = "^kyrina-', rules)


if __name__ == "__main__":
    unittest.main()
