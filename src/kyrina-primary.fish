#!/usr/bin/env fish
# Kyrina primary shell integration. Never changes the users login shell.
set -l root "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set root "$XDG_CONFIG_HOME"
end
set -l data "$HOME/.local/share/kyrina"
if set -q HYPRLAND_INSTANCE_SIGNATURE
    set -l helper "$data/configure-hyprland.py"
    if not test -f "$helper"
        echo "Kyrina: integration tool missing. Reinstall the updated Kyrina preview." >&2
        exit 1
    end
    python3 "$helper"; or exit 1
    read -l -P "Apply backed-up Kyrina startup and slide-top animations? [y/N] " answer < /dev/tty
    if contains -- "$answer" y Y yes YES
        python3 "$helper" --apply
    end
else if set -q NIRI_SOCKET
    set -l file "$root/niri/config.kdl"
    set -l helper "$data/switch-shell.py"
    if not test -f "$file"; or not test -f "$helper"
        echo "Kyrina: Niri config or startup helper missing." >&2
        exit 1
    end
    set -l command "spawn-at-startup \"python3\" \"$helper\""
    echo "Config: $file"
    read -l -P "Enable Kyrina autostart in Niri? [y/N] " answer < /dev/tty
    if contains -- "$answer" y Y yes YES
        if not grep -Fq "$helper" "$file"
            cp -p "$file" "$file.kyrina-backup-"(date +%Y%m%d%H%M%S); or exit 1
            echo "" >> "$file"
            echo "// Kyrina Shell autostart" >> "$file"
            echo "$command" >> "$file"
        end
        echo "Kyrina startup configured for Niri."
    end
else
    echo "Run this tool inside Hyprland or Niri." >&2
    exit 1
end
