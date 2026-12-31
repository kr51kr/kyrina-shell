#!/usr/bin/env python3
"""Observe current external wallpaper paths for Kyrina palette extraction.

Supports swww, hyprpaper, swaybg and Waypaper. Stdout is newline-delimited JSON;
no Pillow, root privileges or extra Arch packages are needed.
"""
import argparse
import configparser
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time


def run(args):
    if not shutil.which(args[0]):
        return ""
    try:
        return subprocess.check_output(
            args, text=True, stderr=subprocess.DEVNULL, timeout=1.3
        )
    except (OSError, subprocess.SubprocessError):
        return ""


def valid_image(value):
    if not value or value.strip().startswith(("color:", "0x", "#")):
        return None
    candidate = Path(value.strip().strip(chr(39) + chr(34))).expanduser()
    try:
        candidate = candidate.resolve(strict=True)
        if not candidate.is_file():
            return None
        if candidate.suffix.lower() not in {
            ".png", ".jpg", ".jpeg", ".webp", ".bmp", ".jxl", ".avif"
        }:
            return None
        st = candidate.stat()
        return {"url": candidate.as_uri(), "mtime": st.st_mtime_ns}
    except OSError:
        return None


def parse_swww(raw):
    result = {}
    for line in raw.splitlines():
        match = re.search(r"\bimage:\s*(.+)$", line, re.IGNORECASE)
        if not match:
            continue
        before = line[:match.start()]
        # swww versions may prefix the output with a daemon namespace.
        parts = [part.strip() for part in before.split(":")]
        output = next((p for p in reversed(parts) if re.match(
            r"^[A-Za-z]+(?:-\d+|-[A-Za-z]+-\d+)$", p
        )), parts[0])
        image = valid_image(match.group(1))
        if image:
            result[output] = image
    return result


def parse_hyprpaper(raw):
    result = {}
    for line in raw.splitlines():
        if ":" not in line:
            continue
        output, value = line.split(":", 1)
        image = valid_image(value)
        if image:
            result[output.strip()] = image
    return result


def swaybg_processes():
    result = {}
    proc = Path("/proc")
    try:
        entries = list(proc.iterdir())
    except OSError:
        return result
    for entry in entries:
        if not entry.name.isdecimal():
            continue
        try:
            if entry.stat().st_uid != os.getuid():
                continue
            args = [arg.decode("utf-8", "replace") for arg in
                    (entry / "cmdline").read_bytes().split(b"\0") if arg]
            if not args or Path(args[0]).name != "swaybg":
                continue
            image_path, output = "", "default"
            for i, arg in enumerate(args[:-1]):
                if arg in ("-i", "--image"):
                    image_path = args[i + 1]
                elif arg in ("-o", "--output"):
                    output = args[i + 1]
            image = valid_image(image_path)
            if image:
                result[output] = image
        except (OSError, PermissionError, ProcessLookupError):
            continue
    return result


def waypaper_saved():
    cfg = Path(os.environ.get("XDG_CONFIG_HOME", str(Path.home() / ".config")))
    target = cfg / "waypaper" / "config.ini"
    if not target.is_file():
        return {}
    parser = configparser.ConfigParser()
    try:
        parser.read(target)
        image = valid_image(parser.get("Settings", "wallpaper", fallback=""))
        if image:
            return {"default": image}
    except (OSError, ValueError, configparser.Error):
        pass
    return {}


def detect():
    for source in (
        lambda: parse_swww(run(["swww", "query", "-a"]) or run(["swww", "query"])),
        lambda: parse_hyprpaper(run(["hyprctl", "hyprpaper", "listactive"])),
        swaybg_processes,
        waypaper_saved,
    ):
        result = source()
        if result:
            return result
    return {}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--once", action="store_true", help="print one JSON snapshot")
    parser.add_argument("--interval", type=float, default=3.0)
    opts = parser.parse_args()
    previous = None
    while True:
        current = detect()
        encoded = json.dumps({"wallpapers": current}, ensure_ascii=False)
        if encoded != previous:
            print(encoded, flush=True)
            previous = encoded
        if opts.once:
            break
        time.sleep(max(1.0, opts.interval))
    return 0


if __name__ == "__main__":
    sys.exit(main())
