#!/usr/bin/env fish
# Manual, confirmed update. Never executed by the background timer.
set -l expected "$argv[1]"
if not string match -qr '^[0-9]+\.[0-9]+\.[0-9]+$' -- "$expected"
    echo "Specify a valid version" >&2
    exit 2
end
set -l base https://raw.githubusercontent.com/kr51kr/kyrina-shell/main
set -l metadata (mktemp)
set -l script (mktemp)
curl -fsSL "$base/updates/latest.json" -o "$metadata"; or exit 1
set -l path (python3 - "$metadata" "$expected" <<'PY'
import json,sys
try:
    d=json.load(open(sys.argv[1],encoding="utf-8"))
    if d["version"] != sys.argv[2]: raise ValueError("version changed")
    path=d["installer"]
    if not path.startswith("releases/") or not path.endswith(".fish") or ".." in path: raise ValueError("invalid path")
    print(path)
except Exception: sys.exit(1)
PY
)
rm -f "$metadata"
if test -z "$path"
    echo "Update metadata is invalid" >&2
    exit 1
end
curl -fsSL "$base/$path" -o "$script"; or exit 1
echo "Kyrina update $expected"
echo "Installer downloaded to $script"
echo "Inspect it before installing. This may change your user configuration."
read -l -P "Install update? [y/N] " confirm
if not contains -- "$confirm" y Y yes YES
    rm -f "$script"
    exit 0
end
fish "$script" --all
set -l result $status
rm -f "$script"
exit $result
