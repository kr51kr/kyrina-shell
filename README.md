# Kyrina Shell 0.5.2 (preview)

Custom Quickshell desktop shell for **Arch Linux** with **Niri / Hyprland**, **Fish**, **Kitty**, and **Fastfetch** branding.

Features: Orbit / Lumen / Focus desktop profiles, dock, launcher, controls, window management, configurable glass effects, terminal customization, hardware/software settings, Kyrina logo for Fastfetch.

## One-command install from Fish

> Review [the installer](./kyrina-0.5.2.fish) before running. It installs Arch packages with sudo confirmation and writes user configuration files.

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish | fish -s -- --all
```

To run after installation:

```fish
qs -c kyrina-052
```

To check or try without permanent installation, download the installer and run `fish kyrina-0.5.2.fish --check` or `--try`.

**Important:** This is a preview. Live testing in Arch Linux, Niri, and Hyprland has not been completed. The installer does not automatically choose hardware-specific GPU drivers. Existing Kyrina install directories are not overwritten. Back up your configuration before installing.

License: GPL-3.0-only (see embedded LICENSE in installer).
