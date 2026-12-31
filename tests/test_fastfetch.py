import json
import os
from pathlib import Path
import runpy
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
ACTIVATE = runpy.run_path(str(ROOT / "scripts" / "activate-fastfetch.py"))


class FastfetchMigrationTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.home = Path(self.tmp.name) / "home"
        self.config = self.home / ".config"
        self.shell = self.config / "quickshell" / "kyrina-052"
        self.shell.mkdir(parents=True)
        self.original_home = os.environ.get("HOME")
        self.original_xdg = os.environ.get("XDG_CONFIG_HOME")
        os.environ["HOME"] = str(self.home)
        os.environ["XDG_CONFIG_HOME"] = str(self.config)
        (self.shell / "kyrina-fastfetch.png").write_bytes(b"\x89PNG\x00mock")
        (self.shell / "kyrina-logo.ansi").write_text("KYRINA", encoding="utf-8")
        (self.shell / "kyrina-fetch.fish").write_text("function kyrina-fetch; end\n")
        (self.shell / "kyrina-auto.fish").write_text("kyrina-fetch\n")
        for name in ("ascii", "glass"):
            (self.shell / f"kyrina-{name}.jsonc").write_text(json.dumps({
                "logo": {"type": "file", "source": "old"},
                "modules": ["os", "kernel"]
            }))
        ff = self.config / "fastfetch"
        ff.mkdir()
        (ff / "config.jsonc").write_text('{"logo": "Caelestia"}')
        (ff / "caelestia.jsonc").write_text('{"logo": "Caelestia"}')
        fish = self.config / "fish"
        (fish / "conf.d").mkdir(parents=True)
        (fish / "functions").mkdir()
        (fish / "conf.d" / "caelestia-fastfetch.fish").write_text(
            'fastfetch --config ~/.config/caelestia/fetch.jsonc\n'
        )
        (fish / "conf.d" / "unrelated.fish").write_text("set -g greeting welcome\n")
        (fish / "config.fish").write_text(
            "set -gx EDITOR nvim\n"
            "fastfetch --config ~/.config/caelestia/fastfetch.jsonc\n"
        )

    def tearDown(self):
        if self.original_home is None:
            os.environ.pop("HOME", None)
        else:
            os.environ["HOME"] = self.original_home
        if self.original_xdg is None:
            os.environ.pop("XDG_CONFIG_HOME", None)
        else:
            os.environ["XDG_CONFIG_HOME"] = self.original_xdg
        self.tmp.cleanup()

    def invoke(self, *args):
        old = sys.argv
        sys.argv = ["activate-fastfetch.py", *args]
        try:
            return ACTIVATE["main"]()
        finally:
            sys.argv = old

    def test_preview_does_not_change_files(self):
        self.assertEqual(self.invoke("--shell-dir", str(self.shell)), 0)
        self.assertIn("Caelestia", (self.config / "fastfetch" / "config.jsonc").read_text())

    def test_apply_backups_kyrina_and_idempotence(self):
        self.assertEqual(self.invoke("--apply", "--shell-dir", str(self.shell)), 0)
        ff = self.config / "fastfetch"
        file_data = json.loads((ff / "config.jsonc").read_text())
        self.assertEqual(file_data["logo"]["source"],
                         str(self.home / ".local/share/kyrina/kyrina-logo.ansi"))
        self.assertFalse((ff / "caelestia.jsonc").exists())
        fish = self.config / "fish"
        self.assertFalse((fish / "conf.d/caelestia-fastfetch.fish").exists())
        self.assertEqual((fish / "conf.d/unrelated.fish").read_text(),
                         "set -g greeting welcome\n")
        icon = self.home / ".local/share/icons/hicolor/64x64/apps/kyrina-shell.png"
        self.assertEqual(icon.read_bytes(), (self.shell / "kyrina-fastfetch.png").read_bytes())
        large_icon = self.home / ".local/share/icons/hicolor/256x256/apps/kyrina-shell.png"
        self.assertEqual(large_icon.read_bytes(), icon.read_bytes())
        launcher = self.home / ".local/share/applications/kyrina-settings.desktop"
        self.assertIn("Icon=kyrina-shell", launcher.read_text())
        self.assertIn("Exec=qs ipc call kyrina settings", launcher.read_text())
        setup = (fish / "config.fish").read_text()
        self.assertIn("set -gx EDITOR nvim", setup)
        self.assertIn("# Disabled by Kyrina Fastfetch", setup)
        backups = list((self.home / ".local/share/kyrina/backups").glob("fastfetch-*"))
        self.assertEqual(len(backups), 1)
        self.assertIn("Caelestia", (backups[0] / "config/fastfetch/config.jsonc").read_text())
        self.assertEqual(self.invoke("--apply", "--shell-dir", str(self.shell)), 0)
        self.assertEqual(len(list((self.home / ".local/share/kyrina/backups").glob("fastfetch-*"))), 1)


if __name__ == "__main__":
    unittest.main()
