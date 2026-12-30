#!/usr/bin/env fish
# Check only. No unattended installation.
set -l root https://raw.githubusercontent.com/kr51kr/kyrina-shell/main
set -l metadata (mktemp); or exit 1
curl --connect-timeout 5 --max-time 15 -fsSL "$root/updates/latest.json" -o "$metadata"
or begin
    rm -f "$metadata"
    exit 0
end
set -l details (python3 -c 'import json,sys,re
try:
 d=json.load(open(sys.argv[1],encoding="utf-8"))
 v=str(d["version"])
 assert re.fullmatch(r"[0-9]+(?:\.[0-9]+){2}",v)
 assert tuple(map(int,v.split(".")))>tuple(map(int,sys.argv[2].split(".")))
 print(v)
 print(str(d.get("notes_ru","")).replace("\n"," ")[:500])
except Exception: sys.exit(0)' "$metadata" 0.5.2)
rm -f "$metadata"
if test (count $details) -lt 2
    exit 0
end
if not type -q notify-send
    echo "Kyrina $details[1]: $details[2]"
    exit 0
end
set -l choice (notify-send --app-name=Kyrina --wait --action=install=Установить --action=later=Позже "Kyrina Shell $details[1] доступна" "$details[2]" 2>/dev/null)
if test "$choice" = install
    if type -q kitty
        kitty --title "Kyrina Update" fish "$HOME/.local/share/kyrina/update-apply.fish" "$details[1]"
    else
        notify-send "Kyrina" "Откройте терминал: fish ~/.local/share/kyrina/update-apply.fish $details[1]"
    end
end
