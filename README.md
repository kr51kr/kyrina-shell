<div align="center">

<img src="assets/kyrina-logo.png" alt="Kyrina Shell — orbital K logo" width="96" height="96" />

# KYRINA SHELL

### Make your desktop feel like yours.

**An expressive, deeply customizable Wayland desktop shell.**  
*Designed for Arch Linux · Built with Quickshell · Made for Niri & Hyprland*

[![Version](https://img.shields.io/badge/version-0.5.2_preview-8b5cf6?style=for-the-badge)](https://github.com/kr51kr/kyrina-shell)
[![Arch](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Fish](https://img.shields.io/badge/Fish_Shell-22c55e?style=for-the-badge)](https://fishshell.com)
[![License](https://img.shields.io/badge/GPL--3.0--only-52525b?style=for-the-badge)](https://www.gnu.org/licenses/gpl-3.0.html)

**[Explore](#-the-experience) · [Features](#-what-makes-kyrina-different) · [Install](#-installation) · [Русский](#-на-русском) · [Status](#-development-status)**

</div>

> **31 December 2026 · Kyrina Fastfetch & adaptive wallpaper colors** — Caelestia Fastfetch greetings are backed up and replaced with Kyrina's own logo, Fish function and default config. External swww/hyprpaper/swaybg/Waypaper wallpaper colors drive the dock and bar. Added first-entry animations, restored Kyrina branding and addressed Overlay/Grid warnings. [Update existing installations and read rollback notes](docs/FASTFETCH-PALETTE-2026-12-31.md). Experimental until live Wayland validation.
>
> **31 December 2026 · Quickshell hotfix** — Corrected Atlas booleans, dynamic calendar date, Hyprland Lua/legacy window focusing, dock app switching, popup slide animation, no-wrap tooltips and panel widget settings. An existing installation is **not updated automatically**. See the [hotfix instructions and rollback guide](docs/HOTFIX-2026-12-31.md). The changes are experimental until tested in a live Wayland session.

---

## ◈ A desktop with character

Kyrina is a customizable desktop shell for existing **Niri** and **Hyprland** Wayland sessions. It brings panels, a dock, application discovery, controls and personal settings into a single visual language.

Inspired by the atmosphere of **Caelestia**, the clarity of **macOS**, and the expressive feel of glass-inspired interfaces, Kyrina aims to make customization feel as natural as using your desktop.

**Not a window manager. Not a Linux distribution.** Kyrina is the interface layer running alongside your compositor.

## ✧ The experience

<table>
<tr><th>◉ Orbit</th><th>◇ Lumen</th><th>⌁ Focus</th></tr>
<tr>
<td><b>Expressive</b><br/>Sidebar-oriented workspace with vivid accents and quick access to controls.</td>
<td><b>Fluid</b><br/>Top bar and macOS-inspired dock for a spacious, familiar workflow.</td>
<td><b>Intentional</b><br/>Compact panel and less visual clutter when your work needs the spotlight.</td>
</tr>
</table>

Each profile has its own appearance preferences. Switch styles without having to rebuild your desktop from scratch.

> **Screenshots are coming.** The project does not yet include verified captures from a real Niri/Hyprland session. We prefer to show actual results rather than misleading mockups.

## ✨ What makes Kyrina different

| Area | Highlights |
|:--|:--|
| **Glass & motion** | Translucent surfaces, adjustable colors, animated elements, configurable glass-style treatments. True background blur depends on compositor support. |
| **Layout freedom** | Panel placement, module order, dock behavior, sizes and spacing, from broad presets to fine-grained adjustments. |
| **Mac-style dock hover** | Cursor-following magnification with smooth falloff across neighboring icons, now included in the main Fish installer. |
| **Everyday tools** | App launcher, pinned apps, calendar, media controls, CPU/RAM information and notification-related UI. |
| **System controls** | Audio, microphone, network, Bluetooth and brightness integrations where the required services/tools are present. |
| **Window management** | Workspace/window integration for Niri and Hyprland, subject to their supported interfaces. |
| **Terminal identity** | Kitty appearance and Fish prompt options, plus Kyrina-themed Fastfetch branding. |
| **Personalization** | Independent profiles, custom HEX accents, wallpaper-related styling, RU/EN interface. |
| **Software setup** | Optional package selection for common applications and system components, with confirmation before installation. |

### Details matter

Kyrina's design goal is to make **small controls feel as important as big choices**: overall density, panel proportions, individual colors, terminal details and interaction preferences should all be yours to adjust.

Some controls are experimental and may behave differently depending on your Wayland compositor and installed services.

---

## ⚡ Installation

**Target platform:** up-to-date Arch Linux, inside an active Niri or Hyprland session, using the **Fish** shell.

### One command

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish | fish -s -- --all
```

This runs the installer and requests permission for required packages through `pacman`. In an active Wayland session, it also offers to stop detected competing panels before starting Kyrina; it never intentionally terminates Hyprland/Niri. This is a one-time process switch, not a persistent change to compositor autostart settings. **Read the [installer source](./kyrina-0.5.2.fish) before piping it into your shell.** Do not run the whole installer as root.

### Safer: inspect and test first

```fish
curl -fL -o kyrina-0.5.2.fish https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish
less kyrina-0.5.2.fish
fish kyrina-0.5.2.fish --check
fish kyrina-0.5.2.fish --try
```

After dependencies are available, install permanently with:

```fish
fish kyrina-0.5.2.fish --install
```

Start Kyrina:

```fish
qs -c kyrina-052
```

### Requirements & compatibility

| Component | Notes |
|:--|:--|
| **OS** | Arch Linux |
| **Compositor** | Niri or Hyprland (existing Wayland session) |
| **Shell framework** | Quickshell + Qt 6 |
| **Terminal** | Fish and Kitty |
| **Supporting tools** | Python, plus optional audio/network/Bluetooth/brightness utilities |
| **Visual effects** | Shader support and compositor capabilities affect results |

The installer includes a Kyrina PNG and Fastfetch presets, installs a Fish startup hook, and leaves existing Fastfetch configuration untouched. Use `kyrina-fetch` to launch the branded preset. GPU-specific drivers **are not selected automatically**. Check hardware generation, kernel and firmware compatibility before installing drivers. The shell does not configure your bootloader or replace your compositor.

---

## 🔔 Autostart & update notifications

The Fish installer can **optionally** configure autostart for the active compositor:

- **Hyprland:** adds `exec-once = qs -c kyrina-052` to the existing `~/.config/hypr/hyprland.conf`.
- **Niri:** adds `spawn-at-startup "qs" "-c" "kyrina-052"` to the existing `~/.config/niri/config.kdl`.
- A backup is saved as `*.kyrina-backup` before editing. The installer asks first and does not disable other shell autostart entries.

You can also opt into **update notifications** via a systemd user timer (every six hours). The checker reads [version metadata](./updates/latest.json) and shows a desktop notification with **what changed**, plus **Install** and **Later** actions. Choosing Install opens Kitty and asks for confirmation before executing a downloaded installer; there is **no unattended upgrade**.

The update timer is not enabled unless you agree during installation. To disable it later:

```fish
systemctl --user disable --now kyrina-update-check.timer
```

The current published version is 0.5.2, so you will not receive an update notification until a newer version is released. This workflow has not yet been verified on a real Hyprland/Niri session.

---

## 🧪 Development status

**Kyrina Shell 0.5.2 is a preview, not a stable release.** The integrated dock magnification change is published in the installer but has not yet been verified in a live Hyprland session.

The self-contained Fish installer and project documentation are published. The implementation has undergone code-level checks, but **end-to-end testing in real Arch Linux sessions with Niri and Hyprland is still pending**. No claim is made that every module works on every setup.

- Back up your personal configuration before testing.
- Test manually before adding Kyrina to compositor autostart.
- Hardware controls require the relevant underlying services.
- Real blur and glass effects depend on the compositor.
- Expect rough edges and report reproducible issues.

**Found a problem?** [Open an issue](https://github.com/kr51kr/kyrina-shell/issues) with your compositor/version, Quickshell version, logs and reproduction steps. Please remove secrets and private paths from logs.

## 🗺️ Direction

**Near term:** real-world Niri/Hyprland testing, compatibility fixes, reliable installation and verified screenshots.

**Longer term:** more refined glass effects, smoother dock interactions, broader personalization, clearer settings UX and better hardware-aware setup.

These are goals, **not promised release dates**.

---

## 🇷🇺 На русском

**Kyrina Shell** — экспериментальная, глубоко настраиваемая оболочка рабочего стола для **Arch Linux**, работающая поверх **Niri** или **Hyprland** на базе **Quickshell**.

Её идея — соединить выразительный дизайн с контролем над мелочами: стеклянные поверхности, анимации, док, панель, управление системой, профили оформления, настройка **Fish + Kitty** и фирменный **Fastfetch**.

### Три профиля

- **Orbit** — боковая панель и яркие акценты.
- **Lumen** — верхняя панель и док в духе macOS.
- **Focus** — минимализм и максимум пространства для работы.

### Установка через Fish

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish | fish -s -- --all
```

Перед запуском проверьте [код установщика](./kyrina-0.5.2.fish). Он может предложить установить системные пакеты. Для диагностики доступен режим `--check`, для пробного запуска — `--try`.

После установки:

```fish
qs -c kyrina-052
```

**Важно:** версия 0.5.2 предварительная. Полная проверка в настоящих сеансах Niri/Hyprland пока не завершена. Сделайте резервную копию настроек и проверьте оболочку вручную перед включением автозапуска.

Об ошибках можно сообщать в [Issues](https://github.com/kr51kr/kyrina-shell/issues).

---

<div align="center">

### ✦ Kyrina Shell
**Your space. Your flow. Your rules.**

*Crafted for the joy of making a desktop your own.*

[Source](./kyrina-0.5.2.fish) · [Issues](https://github.com/kr51kr/kyrina-shell/issues) · [Quickshell](https://quickshell.org/)

<sub>Independent project · GPL-3.0-only · Not affiliated with Caelestia, Apple, Niri or Hyprland.</sub>

</div>
