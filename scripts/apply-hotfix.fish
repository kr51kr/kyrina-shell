#!/usr/bin/env fish
# Apply the published Kyrina QML hotfix to an existing installation.
# No sudo, compositor restart, or process killing.
set -l mode --check
if set -q argv[1]
    set mode "$argv[1]"
end
if not contains -- "$mode" --check --apply
    echo "Usage: fish apply-hotfix.fish [--check | --apply]" >&2
    exit 2
end
set -l config "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set config "$XDG_CONFIG_HOME"
end
set -l target "$config/quickshell/kyrina-052"
if not test -f "$target/shell.qml"
    echo "Kyrina not installed at $target" >&2
    exit 1
end
set -l names Atlas.qml CalendarBox.qml Wm.qml Desk.qml Dock.qml HyprBridge.qml Btn.qml Overlay.qml Studio.qml kyrina-primary.fish
if test "$mode" = --check
    echo "Kyrina patch target: $target"
    printf "  %s\n" $names
    echo "Run --apply to download and install these files with a backup."
    exit 0
end
if not type -q curl
    echo "Missing curl" >&2
    exit 1
end
set -l stage (mktemp -d)
or exit 1
set -l base https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/src
for name in $names
    curl -fsSL "$base/$name" -o "$stage/$name"
    or begin
        echo "Download failed: $name; nothing changed." >&2
        rm -rf -- "$stage"
        exit 1
    end
    if not test -s "$stage/$name"
        echo "Empty download: $name; nothing changed." >&2
        rm -rf -- "$stage"
        exit 1
    end
end
set -l support switch-shell.py configure-hyprland.py
set -l supportUrl https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts
for name in $support
    curl -fsSL "$supportUrl/$name" -o "$stage/$name"
    or begin
        echo "Integration download failed: $name. Nothing changed." >&2
        rm -rf -- "$stage"
        exit 1
    end
end
set -l backup "$target/.kyrina-patch-backup-"(date +%Y%m%d-%H%M%S)
mkdir -p -- "$backup"
or begin
    rm -rf -- "$stage"
    exit 1
end
for name in $names
    cp -p -- "$target/$name" "$backup/$name"
    or begin
        echo "Backup failed. No files replaced." >&2
        rm -rf -- "$stage"
        exit 1
    end
end
set -l data "$HOME/.local/share/kyrina"
mkdir -p -- "$data" "$backup/integration"; or exit 1
for name in $support kyrina-primary.fish
    if test -f "$data/$name"
        cp -p -- "$data/$name" "$backup/integration/$name"; or exit 1
    end
end
set -l applied
for name in $names
    set -l temp (mktemp "$target/.kyrina-patch.XXXXXXXX")
    if test -z "$temp"
        break
    end
    if not cp -- "$stage/$name" "$temp"
        rm -f -- "$temp"
        break
    end
    if not mv -f -- "$temp" "$target/$name"
        rm -f -- "$temp"
        break
    end
    set -a applied "$name"
end
if test (count $applied) -ne (count $names)
    for name in $applied
        cp -f -- "$backup/$name" "$target/$name"
    end
    echo "Kyrina hotfix failed; original files restored from $backup." >&2
    rm -rf -- "$stage"
    exit 1
end
set -l supportOk true
for name in $support kyrina-primary.fish
    if not cp -f -- "$stage/$name" "$data/$name"
        set supportOk false
        break
    end
end
if test "$supportOk" != true
    for name in $names
        cp -f -- "$backup/$name" "$target/$name"
    end
    for name in $support kyrina-primary.fish
        if test -f "$backup/integration/$name"
            cp -f -- "$backup/integration/$name" "$data/$name"
        else
            rm -f -- "$data/$name"
        end
    end
    rm -rf -- "$stage"
    echo "Integration failed. All backed-up files restored." >&2
    exit 1
end
rm -rf -- "$stage"
echo "Kyrina QML and primary-shell integration hotfix installed. Backup: $backup"
echo "Restart the Kyrina Quickshell process for changes to take effect."
echo "To restore: cp -a $backup/. $target/"
