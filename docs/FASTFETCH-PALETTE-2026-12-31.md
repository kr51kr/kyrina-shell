# Kyrina Fastfetch + dynamic wallpaper palette (31 December 2026)

## What changed

**Fastfetch.** The Kyrina activation helper replaces the *default* Fastfetch
config with Kyrina ASCII branding and installs the Kyrina image/ANSI assets and
Fish startup function. It backs up and disables Caelestia-specific Fastfetch
presets and greetings, and comments direct old Fastfetch greeting lines in
`fish/config.fish`. Existing unrelated Fish settings and Fastfetch presets
are preserved. The helper does not uninstall Caelestia applications or remove
Caelestia's whole configuration directory.

**Wallpaper palette.** When Kyrina is set to `Wallpaper → External`, a
small Python observer reads the active wallpaper via `swww query`,
`hyprctl hyprpaper listactive`, running `swaybg`, or Waypaper's selected
file. Quickshell's built-in `ColorQuantizer` derives an accent without Pillow,
matugen, or other image-processing packages. The accent and softly tinted
background flow into the dock, bar, and shared surfaces, with color transitions.
With multiple monitors, the current focused monitor controls the shell-wide
accent. Not all external wallpaper managers expose an active image path.

**Branding.** The Kyrina PNG replaces the old star in the Settings header,
Quick Setup, Glass controls and primary-shell action.

**Warnings.** `Overlay.qml` no longer binds `visible` and `activeHere`
through each other, and `Bar.qml` uses an unconstrained Grid axis.
The bar, dock and overlays have subtle entrance animations.

## Apply to an existing Kyrina installation (Fish)

Preview which packaged files will be updated:

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/apply-hotfix.fish | fish -s -- --check
```

Install the fix and activate Kyrina Fastfetch:

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/apply-hotfix.fish | fish -s -- --apply
```

The updater backs up replaced Kyrina files to
`~/.config/quickshell/kyrina-052/.kyrina-patch-backup-<timestamp>/`.
The Fastfetch migrator separately saves old configs under
`~/.local/share/kyrina/backups/fastfetch-<timestamp>/`.

To preview only the Fastfetch changes after installing the helper:

```fish
python3 ~/.local/share/kyrina/activate-fastfetch.py
```

To enforce Kyrina branding again:

```fish
python3 ~/.local/share/kyrina/activate-fastfetch.py --apply
```

**Review the script before running it** if you have a custom Fish greeting;
the default Fastfetch config and Caelestia-specific greeting hooks will be
replaced or disabled (with backups).

## Testing

Use a new Fish terminal for Fastfetch verification and restart `qs` for QML
changes. Select a red/black external wallpaper, then check that dock and panel
change their accent. To see the active wallpaper path Kyrina detects:

```fish
python3 ~/.config/quickshell/kyrina-052/wallpaper-watch.py --once
```

If that prints an empty `wallpapers` mapping, your wallpaper manager cannot
currently be identified by the built-in adapters; the shell keeps a safe
fallback accent.

Logs:

```fish
qs -c kyrina-052 2>&1 | tee ~/kyrina-qs.log
```

## Verification status

GitHub Actions covers Fish extraction and syntax, mirrored QML source, Python
syntax, migration tests, and watcher parsing. It does not run a graphical
Hyprland or Niri session, so the graphical behavior still needs live validation.
