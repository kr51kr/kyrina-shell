#!/usr/bin/env python3
"""Configure Kyrina autostart and slide-top animations for the active Hyprland format.

Without --apply this prints a unified diff. The only existing lines it removes
are obsolete Kyrina autostart lines created by older Kyrina installers.
"""
import argparse
import difflib
import json
import os
import pathlib
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime

OLD_CONF = re.compile(r"^\s*exec-once\s*=\s*(?:qs|quickshell)\s+-c\s+kyrina-052\s*$")
OLD_LUA = re.compile(r'^\s*hl\.exec_once\(["\'](?:qs|quickshell) -c kyrina-052["\']\)\s*$')
START = "KYRINA MANAGED START"
END = "KYRINA MANAGED END"


def hypr_version():
    try:
        info = json.loads(subprocess.check_output(
            ["hyprctl", "version", "-j"], stderr=subprocess.DEVNULL, timeout=3
        ))
        value = str(info.get("tag", info.get("version", ""))).lstrip("v")
        match = re.search(r"(\d+)\.(\d+)", value)
        return tuple(map(int, match.groups())) if match else (0, 54)
    except (OSError, subprocess.SubprocessError, ValueError, KeyError):
        return (0, 54)


def fragment_text(lua, version):
    if lua:
        return """-- Kyrina animation rules for Hyprland >= 0.55.
hl.animation({leaf = "windowsIn", enabled = true, speed = 5, curve = "default", style = "slide top"})
hl.animation({leaf = "windowsOut", enabled = true, speed = 4, curve = "default", style = "slide top"})
hl.animation({leaf = "layersIn", enabled = true, speed = 4, curve = "default", style = "slide top"})
hl.animation({leaf = "layersOut", enabled = true, speed = 3, curve = "default", style = "slide top"})
hl.layer_rule({
    match = { namespace = "^kyrina-(bar|dock|overlay|toast|osd|notify).*$" },
    animation = "slide top",
})
"""
    namespace = ("match:namespace ^kyrina-.*$" if version >= (0, 53)
                 else "^kyrina-.*$")
    return ("""# Kyrina animations for legacy hyprland.conf
animations {
    animation = windowsIn, 1, 5, default, slide top
    animation = windowsOut, 1, 4, default, slide top
    animation = layersIn, 1, 4, default, slide top
    animation = layersOut, 1, 3, default, slide top
}
""" + "layerrule = animation slide top, " + namespace + "\n")


def remove_managed(old, lua):
    begin = re.escape("-- " + START if lua else "# " + START)
    end = re.escape("-- " + END if lua else "# " + END)
    old = re.sub(r"(?m)^" + begin + r"\n.*?^" + end + r"\n?",
                 "", old, flags=re.DOTALL)
    lines = []
    for line in old.splitlines(keepends=True):
        if not lua and OLD_CONF.fullmatch(line.strip()):
            continue
        if lua and OLD_LUA.fullmatch(line.strip()):
            continue
        # Earlier Kyrina previews inserted an unmarked Python startup entry.
        # Remove only that exact Kyrina helper; preserve unrelated exec commands.
        if ".local/share/kyrina/switch-shell.py" in line and (
            ((not lua) and re.match(r"^\\s*exec-once\\s*=", line))
            or (lua and re.match(r"^\\s*hl\\.(exec_once|exec_cmd)\\(", line))
        ):
            continue
        lines.append(line)
    return "".join(lines).rstrip() + "\n"


def build_main(old, lua, fragment, launcher):
    old = remove_managed(old, lua)
    if lua:
        managed = ("-- " + START + "\n"
                   + "require(" + json.dumps(fragment.stem) + ")\n"
                   + "hl.on(\"hyprland.start\", function()\n"
                   + "    hl.exec_cmd(" + json.dumps("python3 " + shlex.quote(str(launcher))) + ")\n"
                   + "end)\n"
                   + "-- " + END + "\n")
    else:
        managed = ("# " + START + "\n"
                   + "source = " + str(fragment) + "\n"
                   + "exec-once = python3 " + shlex.quote(str(launcher)) + "\n"
                   + "# " + END + "\n")
    return old + "\n" + managed


def atomic_replace(path, content):
    fd, tmp = tempfile.mkstemp(prefix=".kyrina-", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
        if path.exists():
            os.chmod(tmp, path.stat().st_mode & 0o777)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write backed-up changes")
    opts = parser.parse_args()
    root = pathlib.Path(os.environ.get("XDG_CONFIG_HOME", "~/.config")).expanduser()
    hypr = root / "hypr"
    lua_path = hypr / "hyprland.lua"
    conf_path = hypr / "hyprland.conf"
    target = lua_path if lua_path.exists() else conf_path
    if not target.is_file():
        parser.error("Neither hyprland.lua nor hyprland.conf exists; refusing to generate a new compositor config")
    lua = target.suffix == ".lua"
    fragment = hypr / ("kyrina_animations.lua" if lua else "kyrina-animations.conf")
    launcher = pathlib.Path.home() / ".local/share/kyrina/switch-shell.py"
    if opts.apply and not launcher.is_file():
        parser.error(f"Kyrina startup helper missing: {launcher}")
    version = hypr_version()
    original = target.read_text(encoding="utf-8")
    replacement = build_main(original, lua, fragment, launcher)
    rules = fragment_text(lua, version)
    old_rules = fragment.read_text(encoding="utf-8") if fragment.exists() else ""
    for path, previous, current in ((target, original, replacement),
                                    (fragment, old_rules, rules)):
        changes = "".join(difflib.unified_diff(previous.splitlines(True),
                 current.splitlines(True), fromfile=str(path)+" (before)", tofile=str(path)+" (after)"))
        if changes:
            print(changes)
    if not opts.apply:
        print("Preview only. Run again with --apply to install after review.")
        return 0
    now = datetime.now().strftime("%Y%m%d-%H%M%S")
    for path, content in ((fragment, rules), (target, replacement)):
        if path.exists():
            backup = path.with_name(path.name + ".kyrina-backup-" + now)
            shutil.copy2(path, backup)
            print("Backup:", backup)
        atomic_replace(path, content)
        print("Updated:", path)
    print("Kyrina configured. A future Hyprland login will start the shell.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
