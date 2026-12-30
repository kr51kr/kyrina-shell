#!/usr/bin/env fish
# Repair Kyrina Fastfetch branding in an existing 0.5.2 installation.
# No sudo, no compositor changes, no overwrite of user's default Fastfetch config.
set -l config "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set config "$XDG_CONFIG_HOME"
end
set -l shell "$config/quickshell/kyrina-052"
set -l data "$HOME/.local/share/kyrina"
set -l fastfetch "$config/fastfetch"
set -l fishconfig "$config/fish"
if not test -f "$shell/kyrina-fastfetch.png"
    echo "Missing Kyrina logo at $shell" >&2
    exit 1
end
mkdir -p "$data" "$fastfetch" "$fishconfig/functions" "$fishconfig/conf.d"; or exit 1
cp -f "$shell/kyrina-fastfetch.png" "$data/kyrina-fastfetch.png"; or exit 1
cp -f "$shell/kyrina-logo.ansi" "$data/kyrina-logo.ansi"; or exit 1
for kind in glass ascii
    set -l source "$shell/kyrina-$kind.jsonc"
    set -l destination "$fastfetch/kyrina-$kind.jsonc"
    set -l temporary (mktemp "$fastfetch/.kyrina.XXXXXXXX"); or exit 1
    python3 -c 'import json,sys,pathlib
with open(sys.argv[1],encoding="utf-8") as f: config=json.load(f)
config["logo"]["source"]=str(pathlib.Path(sys.argv[3]).expanduser().resolve()/sys.argv[4])
with open(sys.argv[2],"w",encoding="utf-8") as f: json.dump(config,f,indent=2)
' "$source" "$temporary" "$data" (test "$kind" = glass; and echo kyrina-fastfetch.png; or echo kyrina-logo.ansi)
    or begin
        rm -f "$temporary"
        exit 1
    end
    mv -f "$temporary" "$destination"; or exit 1
end
cp -f "$shell/kyrina-fetch.fish" "$fishconfig/functions/kyrina-fetch.fish"; or exit 1
cp -f "$shell/kyrina-auto.fish" "$fishconfig/conf.d/kyrina-fastfetch.fish"; or exit 1
echo "Kyrina Fastfetch repaired. Open a new Fish terminal or run: kyrina-fetch"
