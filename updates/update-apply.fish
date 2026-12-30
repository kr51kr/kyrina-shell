#!/usr/bin/env fish
# Manual confirmed update only.
set -l expected "$argv[1]"
if not string match -qr '^[0-9]+\.[0-9]+\.[0-9]+$' -- "$expected"
    exit 2
end
set -l base https://raw.githubusercontent.com/kr51kr/kyrina-shell/main
set -l metadata (mktemp); or exit 1
set -l script (mktemp); or exit 1
curl -fsSL "$base/updates/latest.json" -o "$metadata"; or exit 1
set -l path (python3 -c 'import json,sys
try:
 d=json.load(open(sys.argv[1],encoding="utf-8"))
 assert d["version"]==sys.argv[2]
 p=d["installer"]
 assert p.startswith("releases/") and p.endswith(".fish") and ".." not in p
 print(p)
except Exception: sys.exit(1)' "$metadata" "$expected")
rm -f "$metadata"
if test -z "$path"
    rm -f "$script"
    exit 1
end
curl -fsSL "$base/$path" -o "$script"; or exit 1
echo "Kyrina $expected: installer downloaded to $script"
echo "Review the downloaded script before continuing."
read -l -P "Install update? [y/N] " confirm
if not contains -- "$confirm" y Y yes YES
    rm -f "$script"
    exit 0
end
fish "$script" --all
set -l result $status
rm -f "$script"
exit $result
