#!/usr/bin/env python3
"""Start Kyrina, then gracefully stop recognized competing panels owned by this user.

Never kills Hyprland, Niri, the session manager, or unrelated applications.
"""
import os
import pathlib
import signal
import subprocess
import sys
import time

KNOWN = {"waybar", "eww", "ags"}
OTHER_QS = {"caelestia", "noctalia", "end4", "kyrina-05", "kyrina-051"}
TARGET = "kyrina-052"


def competing_processes():
    current = os.getpid()
    uid = os.getuid()
    for entry in pathlib.Path("/proc").iterdir():
        if not entry.name.isdecimal():
            continue
        pid = int(entry.name)
        if pid == current:
            continue
        try:
            if entry.stat().st_uid != uid:
                continue
            argv = (entry / "cmdline").read_bytes().split(b"\0")
            argv = [x.decode("utf-8", "replace") for x in argv if x]
            if not argv:
                continue
            name = pathlib.Path(argv[0]).name
            if name in KNOWN:
                yield pid, name
            elif name in {"qs", "quickshell"}:
                for i, arg in enumerate(argv[:-1]):
                    if arg in {"-c", "--config"} and argv[i + 1] in OTHER_QS:
                        yield pid, f"quickshell:{argv[i + 1]}"
                        break
        except (OSError, PermissionError, ProcessLookupError):
            continue


def main():
    if not os.environ.get("WAYLAND_DISPLAY"):
        print("Kyrina: not in a Wayland session", file=sys.stderr)
        return 2
    if not (os.environ.get("HYPRLAND_INSTANCE_SIGNATURE") or os.environ.get("NIRI_SOCKET")):
        print("Kyrina: requires Hyprland or Niri", file=sys.stderr)
        return 2
    # Replace legacy Caelestia Fastfetch startup before launching the primary panel.
    activator = pathlib.Path(__file__).with_name("activate-fastfetch.py")
    if activator.is_file():
        try:
            completed = subprocess.run(
                [sys.executable, str(activator), "--apply"],
                check=False, capture_output=True, text=True, timeout=12
            )
            if completed.returncode:
                print("Kyrina Fastfetch activation failed: " +
                      completed.stderr.strip(), file=sys.stderr)
            elif completed.stdout.strip():
                print(completed.stdout.strip())
        except (OSError, subprocess.SubprocessError) as exc:
            print(f"Kyrina Fastfetch activation error: {exc}", file=sys.stderr)
    try:
        child = subprocess.Popen(["qs", "-c", TARGET], start_new_session=True)
    except OSError as exc:
        print(f"Kyrina: cannot start Quickshell: {exc}", file=sys.stderr)
        return 1
    time.sleep(3)
    if child.poll() is not None:
        print("Kyrina exited during startup; other panels remain running.", file=sys.stderr)
        return 1
    # Only user-owned, explicitly recognized panels. No killall/pkill -f.
    for pid, name in competing_processes():
        try:
            os.kill(pid, signal.SIGTERM)
            print(f"Kyrina: stopped {name} (pid {pid})")
        except (OSError, ProcessLookupError):
            pass
    print(f"Kyrina started (pid {child.pid}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
