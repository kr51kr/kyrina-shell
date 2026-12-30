#!/usr/bin/env fish
# Kyrina update notifier. Never installs updates without user consent.
set -l root https://raw.githubusercontent.com/kr51kr/kyrina-shell/main
set -l metadata (mktemp)
or exit 1
curl --connect-timeout 5 --max-time 15 -fsSL "$root/updates/latest.json" -o "$metadata"
or begin
    rm -f "$metadata"
    exit 0
end
set -l current 0.5.2
set -l details (python3 - "$metadata" "$current" <<'PY'
import json,sys,re
try:
    data=json.load(open(sys.argv[1],encoding="utf-8"))
    version=str(data["version"])
    if not re.fullmatch(r"[0-9]+(?:\.[0-9]+){2}",version):
        raise ValueError("bad version")
    current=tuple(map(int,sys.argv[2].split(".")))
    latest=tuple(map(int,version.split(".")))
    if latest<=current: sys.exit(0)
    notes=str(data.get("notes_ru","")).replace("\n"," ")[:500]
    print(version)
    print(notes)
except Exception:
    sys.exit(0)
PY
)
rm -f "$metadata"
if test (count $details) -lt 2
    exit 0
end
set -l version "$details[1]"
set -l notes "$details[2]"
if not type -q notify-send
    echo "Kyrina $version: $notes"
    exit 0
end
set -l choice (notify-send --app-name=Kyrina --wait --action=install=Установить --action=later=Позже "Kyrina Shell $version доступна" "$notes" 2>/dev/null)
if test "$choice" = install
    if type -q kitty
        kitty --title "Kyrina Update" fish -c "fish ~/.local/share/kyrina/update-apply.fish $version"
    else
        notify-send "Kyrina" "Для обновления откройте терминал и выполните: fish ~/.local/share/kyrina/update-apply.fish $version"
    end
end
