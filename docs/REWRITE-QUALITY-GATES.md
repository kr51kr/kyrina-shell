# Kyrina rewrite — quality gates

The 0.5.2 installer is a preview and **must not be treated as stable**.

## Immediate bugfix

`scripts/repair-fastfetch.fish` repairs Kyrina-branded Fastfetch configurations in an existing installation without reinstalling the shell. It resolves the image path to an absolute path instead of passing the literal `$HOME` through Fastfetch JSON.

Run from a downloaded copy:

```fish
fish scripts/repair-fastfetch.fish
kyrina-fetch
```

## Full rewrite acceptance criteria

1. **Dock:** every icon has a valid action, click works while magnified, right-click pins/unpins, keyboard accessibility, no transparent overlay stealing input.
2. **Settings:** clear labels, categorized controls, validation, reset, persistence, accessible navigation.
3. **Branding:** Kyrina mark displayed in bar, launcher, Fastfetch; text fallback for non-Kitty terminals.
4. **Motion:** consistent duration tokens, no animation on reduced-motion, no dropped frames on ordinary hardware.
5. **Compositor:** separate Hyprland and Niri adapters, IPC failure handling, no compositor restart.
6. **Installer:** Fish syntax checks, repeatable updates, backups, rollback, safe autostart, no killing unrelated processes.
7. **Update system:** signed/checksummed releases, real changelog, explicit confirmation, rollback on failure.
8. **Testing:** QML load and runtime smoke tests on both compositors, two-monitor/HiDPI, fresh and existing installs.

**Do not announce a bug-free release until all gates pass.** A clean static check does not replace a live Wayland test.
