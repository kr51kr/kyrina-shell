#!/usr/bin/env fish
# Kyrina Fastfetch: back up/remove Caelestia-specific integration, restore Kyrina.
# Does not remove unrelated Fastfetch presets or other shells.
set -l config "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set config "$XDG_CONFIG_HOME"
end
set -l shell "$config/quickshell/kyrina-052"
set -l helper "$HOME/.local/share/kyrina/activate-fastfetch.py"
if not test -f "$shell/kyrina-ascii.jsonc"
    echo "Kyrina shell assets are missing: $shell" >&2
    exit 1
end
if not test -f "$helper"
    set -l scratch (mktemp)
    or exit 1
    curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/activate-fastfetch.py -o "$scratch"
    or begin
        rm -f -- "$scratch"
        echo "Could not download Kyrina Fastfetch migration tool" >&2
        exit 1
    end
    python3 "$scratch" --apply --shell-dir "$shell"
    set -l result $status
    rm -f -- "$scratch"
    exit $result
end
python3 "$helper" --apply --shell-dir "$shell"
