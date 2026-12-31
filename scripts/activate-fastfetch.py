#!/usr/bin/env python3
"""Safely replace Caelestia Fastfetch integration with Kyrina.

No sudo. Changes are restricted to Fastfetch and Fish greeting/config files.
All existing files that would be modified or removed are backed up first.
"""
import argparse
import datetime
import json
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile


def config_root():
    return Path(os.environ.get("XDG_CONFIG_HOME", str(Path.home() / ".config"))).expanduser()


def safe_read(path):
    if path.is_symlink() or not path.is_file():
        return None
    try:
        return path.read_bytes()
    except OSError:
        return None


def fish_without_competing_greetings(text, *, config_file=False):
    """Disable only known Fastfetch startup calls, not unrelated Fish settings."""
    result = []
    for line in text.splitlines(keepends=True):
        value = line.strip()
        low = value.lower()
        if not value or value.startswith("#"):
            result.append(line)
            continue
        caelestia_fetch = "caelestia" in low and any(
            item in low for item in ("fastfetch", "fetch", "greeting", "logo")
        )
        plain_fetch = config_file and bool(re.match(
            r"^(?:command\s+)?fastfetch(?:\s|$)", value
        ))
        if caelestia_fetch or plain_fetch:
            result.append("# Disabled by Kyrina Fastfetch: " + line)
        else:
            result.append(line)
    return "".join(result)


def get_operations(home, root, shell):
    ff = root / "fastfetch"
    fish = root / "fish"
    data = home / ".local" / "share" / "kyrina"
    assets = {
        "kyrina-fastfetch.png": data / "kyrina-fastfetch.png",
        "kyrina-logo.ansi": data / "kyrina-logo.ansi",
        "kyrina-fetch.fish": fish / "functions" / "kyrina-fetch.fish",
        "kyrina-auto.fish": fish / "conf.d" / "kyrina-fastfetch.fish",
    }
    for name in assets:
        if safe_read(shell / name) is None:
            raise FileNotFoundError("Kyrina asset missing or is a symlink: " + str(shell / name))
    files = {}
    for name, dst in assets.items():
        files[dst] = safe_read(shell / name)

    # One shared Kyrina icon for icon themes and the application launcher.
    share = Path(os.environ.get("XDG_DATA_HOME", str(home / ".local" / "share"))).expanduser()
    files[share / "icons" / "hicolor" / "64x64" / "apps" / "kyrina-shell.png"] = (
        safe_read(shell / "kyrina-fastfetch.png")
    )
    files[share / "icons" / "hicolor" / "256x256" / "apps" / "kyrina-shell.png"] = (
        safe_read(shell / "kyrina-fastfetch.png")
    )
    desktop_entry = """[Desktop Entry]
Version=1.0
Type=Application
Name=Kyrina Settings
Name[ru]=Настройки Kyrina
Comment=Open the Kyrina Shell settings
Comment[ru]=Открыть настройки Kyrina Shell
Exec=qs ipc call kyrina settings
TryExec=qs
Icon=kyrina-shell
Terminal=false
Categories=Settings;System;
StartupNotify=false
"""
    files[share / "applications" / "kyrina-settings.desktop"] = desktop_entry.encode("utf-8")

    for variant in ("ascii", "glass"):
        source = shell / ("kyrina-" + variant + ".jsonc")
        raw = safe_read(source)
        if raw is None:
            raise FileNotFoundError("Kyrina Fastfetch preset missing: " + str(source))
        obj = json.loads(raw.decode("utf-8"))
        obj["logo"]["source"] = str(assets[
            "kyrina-fastfetch.png" if variant == "glass" else "kyrina-logo.ansi"
        ])
        content = (json.dumps(obj, indent=2, ensure_ascii=False) + "\n").encode("utf-8")
        files[ff / ("kyrina-" + variant + ".jsonc")] = content
        if variant == "ascii":
            # Replace the default, too: bare fastfetch must show Kyrina.
            files[ff / "config.jsonc"] = content

    # Remove Caelestia-specific Fastfetch presets, but never unrelated presets.
    if ff.is_dir():
        for path in ff.iterdir():
            if path.is_file() and not path.is_symlink() and "caelestia" in path.name.lower():
                files[path] = None

    for directory in (fish / "conf.d", fish / "functions"):
        if not directory.is_dir():
            continue
        for path in directory.glob("*.fish"):
            if path.is_symlink() or path.name in ("kyrina-fastfetch.fish", "kyrina-fetch.fish"):
                continue
            raw = safe_read(path)
            if raw is None:
                continue
            content = raw.decode("utf-8", "replace")
            low = content.lower()
            # A dedicated Caelestia greeting script should not run at all.
            is_caelestia_hook = "caelestia" in path.name.lower() and (
                "fastfetch" in low or "fetch" in path.name.lower()
            )
            is_old_greeting = path.name == "fish_greeting.fish" and (
                "caelestia" in low and any(x in low for x in ("fastfetch", "logo", "fetch"))
            )
            if is_caelestia_hook or is_old_greeting:
                files[path] = None
            elif "caelestia" in low and any(x in low for x in ("fastfetch", "fetch", "logo")):
                cleaned = fish_without_competing_greetings(content, config_file=True).encode("utf-8")
                if cleaned != raw:
                    files[path] = cleaned

    config = fish / "config.fish"
    raw = safe_read(config)
    if raw is not None:
        cleaned = fish_without_competing_greetings(
            raw.decode("utf-8", "replace"), config_file=True
        ).encode("utf-8")
        if cleaned != raw:
            files[config] = cleaned

    return [(p, content) for p, content in files.items()
            if (current := safe_read(p)) != content and
            (content is not None or current is not None)]


def backup_path(path, home, config):
    share = Path(os.environ.get("XDG_DATA_HOME", str(home / ".local" / "share"))).expanduser()
    try:
        return Path("config") / path.relative_to(config)
    except ValueError:
        try:
            return Path("data") / path.relative_to(home / ".local" / "share" / "kyrina")
        except ValueError:
            return Path("share") / path.relative_to(share)


def replace_atomic(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor, temporary = tempfile.mkstemp(prefix=".kyrina-fastfetch-", dir=str(path.parent))
    try:
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(content)
        if path.exists():
            os.chmod(temporary, path.stat().st_mode & 0o777)
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="apply changes and back up originals")
    parser.add_argument("--shell-dir", type=Path, help="Kyrina shell installation")
    args = parser.parse_args()
    home = Path.home()
    root = config_root()
    shell = args.shell_dir or root / "quickshell" / "kyrina-052"
    try:
        operations = get_operations(home, root, shell)
    except (OSError, ValueError, KeyError) as error:
        print("Kyrina Fastfetch: " + str(error), file=sys.stderr)
        return 1
    if not operations:
        print("Kyrina Fastfetch already active; nothing to change.")
        return 0
    for path, content in operations:
        print(("REMOVE " if content is None else "SET    ") + str(path))
    if not args.apply:
        print("Preview only. Re-run with --apply to back up and apply.")
        return 0

    backup_root = home / ".local" / "share" / "kyrina" / "backups"
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    backup = backup_root / ("fastfetch-" + stamp)
    # Make the backup complete before touching any existing file.
    applied = []
    try:
        for path, _ in operations:
            if path.exists():
                if path.is_symlink():
                    raise RuntimeError("Refusing to replace symlink: " + str(path))
                dest = backup / backup_path(path, home, root)
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(path, dest)
        for path, content in operations:
            if content is None:
                path.unlink(missing_ok=True)
            else:
                replace_atomic(path, content)
            applied.append(path)
    except (OSError, RuntimeError) as error:
        print("Kyrina Fastfetch failed: " + str(error), file=sys.stderr)
        for path in reversed(applied):
            original = backup / backup_path(path, home, root)
            try:
                if original.is_file():
                    replace_atomic(path, original.read_bytes())
                    os.chmod(path, original.stat().st_mode & 0o777)
                else:
                    path.unlink(missing_ok=True)
            except OSError as restore_error:
                print("Restore error: " + str(restore_error), file=sys.stderr)
        print("Saved originals are in " + str(backup), file=sys.stderr)
        return 1
    print("Kyrina Fastfetch activated. Backup: " + str(backup))
    return 0


if __name__ == "__main__":
    sys.exit(main())
