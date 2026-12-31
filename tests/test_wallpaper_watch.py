from pathlib import Path
import runpy
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
WATCH = runpy.run_path(str(ROOT / "scripts" / "wallpaper-watch.py"))


class WallpaperWatchTests(unittest.TestCase):
    def test_swww_and_hyprpaper_paths(self):
        with tempfile.TemporaryDirectory() as temp:
            image = Path(temp) / "red-black wallpaper.png"
            image.write_bytes(b"png")
            uri = image.as_uri()
            a = WATCH["parse_swww"](
                f"swww: HDMI-A-1: 1920x1080, scale: 1, currently displaying: image: {image}\n"
            )
            self.assertEqual(a["HDMI-A-1"]["url"], uri)
            b = WATCH["parse_hyprpaper"](f"HDMI-A-1: {image}\n")
            self.assertEqual(b["HDMI-A-1"]["url"], uri)

    def test_invalid_images_ignored(self):
        self.assertIsNone(WATCH["valid_image"](""))
        self.assertEqual(WATCH["parse_swww"](
            "eDP-1: 1920x1080, scale: 1, currently displaying: color: #000000"), {})
        self.assertEqual(WATCH["parse_hyprpaper"]("eDP-1: /no/image.png"), {})


if __name__ == "__main__":
    unittest.main()
