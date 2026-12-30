<div align="center">

# ✦ Kyrina Shell

### Your desktop. Your atmosphere.

**A customizable, glass-inspired Wayland shell for Arch Linux.**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-supported-1793D1?style=flat-square&logo=archlinux&logoColor=white)](https://archlinux.org/)
[![Niri](https://img.shields.io/badge/Niri-preview-8B5CF6?style=flat-square)](https://github.com/YaLTeR/niri)
[![Hyprland](https://img.shields.io/badge/Hyprland-preview-38BDF8?style=flat-square)](https://hypr.land/)
[![Fish](https://img.shields.io/badge/Fish-shell-22C55E?style=flat-square)](https://fishshell.com/)
[![Version](https://img.shields.io/badge/version-0.5.2_preview-6366F1?style=flat-square)](#project-status)

*Fluid motion · Translucent surfaces · Personal expression*

[Установка](#-быстрая-установка) · [Возможности](#-возможности) · [English](#-english)

</div>

---

## 🌌 Знакомьтесь, Kyrina

**Kyrina Shell** — проект на базе [Quickshell](https://quickshell.org/), который превращает обычный рабочий стол Wayland в персональное пространство.

Вдохновлённая эстетикой **Caelestia**, **macOS** и современными интерфейсами с эффектами стекла, Kyrina объединяет выразительный дизайн и глубокую настройку. От размера дока до поведения Fish — интерфейс можно подстроить под себя.

> **Не просто тема оформления.** Kyrina — набор компонентов рабочего стола для уже запущенного Niri или Hyprland. Это не отдельный оконный менеджер и не полноценный дистрибутив.

## ✨ Возможности

| | |
|---|---|
| 🪟 **Glass-inspired UI** | Полупрозрачные поверхности, акценты, анимации и настраиваемые эффекты стекла. Реальное размытие зависит от композитора. |
| 🧭 **Три профиля** | **Orbit** — боковая панель; **Lumen** — верхняя панель и док; **Focus** — компактный рабочий стол. |
| 🎛️ **Глубокая настройка** | Панели, док, размеры, цвета, анимации, виджеты и отдельные параметры профилей. |
| 🚀 **Док и лаунчер** | Поиск приложений, закрепление избранного и работа с запущенными окнами. |
| 🎵 **Центр управления** | Звук, сеть, Bluetooth, медиаплеер, календарь и системная информация при наличии необходимых служб. |
| 🐟 **Fish + Kitty** | Настройка приглашения Fish и внешнего вида терминала из интерфейса Kyrina. |
| 💻 **Niri + Hyprland** | Интеграция с рабочими пространствами и окнами через возможности композитора. |
| 📦 **Software Center** | Выбор базовых программ и компонентов системы; установка с подтверждением. |
| 💜 **Kyrina identity** | Фирменный знак и оформление Fastfetch. |
| 🌍 **RU / EN** | Русский и английский интерфейс. |

### Три настроения — один рабочий стол

**Orbit** · Пространство и выразительная боковая панель.

**Lumen** · Чистые линии, верхняя панель и док в духе macOS.

**Focus** · Меньше отвлекающих деталей, больше места для работы.

## ⚡ Быстрая установка

Для **Arch Linux** в терминале **Fish**, внутри сеанса **Niri или Hyprland**:

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish | fish -s -- --all
```

Команда загружает [установщик](./kyrina-0.5.2.fish), предлагает установку зависимостей через `pacman` и разворачивает Kyrina. **Перед выполнением рекомендуем изучить скрипт:** запуск кода напрямую из сети требует доверия к источнику.

Запуск установленной оболочки:

```fish
qs -c kyrina-052
```

### Сначала попробовать

Если хотите сначала проверить систему и конфигурацию:

```fish
curl -fL -o kyrina-0.5.2.fish https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish
fish kyrina-0.5.2.fish --check
fish kyrina-0.5.2.fish --try
```

Для постоянной установки без автоматической установки пакетов используйте `fish kyrina-0.5.2.fish --install` после подготовки зависимостей.

## 🛠️ Требования

- Arch Linux с рабочим сеансом **Niri** или **Hyprland**
- **Quickshell**, Qt 6, **Fish**, **Kitty**, Python
- Дополнительные утилиты и службы для управления звуком, сетью, Bluetooth и яркостью
- Для отдельных визуальных эффектов — поддержка со стороны композитора и графического стека

Установка не подбирает автоматически специфичные для видеокарты драйверы. Проверьте их совместимость с вашим оборудованием и ядром отдельно.

## 🚧 Project status

**Version 0.5.2 — Preview / Experimental**

Исходный код и установщик опубликованы, но полноценное тестирование в реальных сеансах Arch Linux, Niri и Hyprland **ещё не завершено**. Некоторые функции могут требовать дополнительных зависимостей, а эффекты стекла могут выглядеть по-разному в разных композиторах.

Перед установкой сохраните резервные копии пользовательских настроек. Не включайте автозапуск до успешной проверки.

## 🇬🇧 English

**Kyrina Shell** is an experimental, highly customizable [Quickshell](https://quickshell.org/) desktop shell for Arch Linux, designed for existing **Niri** and **Hyprland** sessions.

Inspired by Caelestia, macOS, and translucent interface design, it brings together three distinct desktop profiles, a configurable dock and launcher, control panels, media widgets, and Fish/Kitty customization.

**Install from Fish** (review the script first):

```fish
curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/kyrina-0.5.2.fish | fish -s -- --all
```

Launch with `qs -c kyrina-052`. This is a **preview build**, not yet validated end-to-end on real Niri/Hyprland desktops. Compositor-specific effects and hardware integrations may vary.

---

<div align="center">

**Kyrina Shell** · *Make your desktop feel like yours.*

Built with 💜 for the Wayland community.

**GPL-3.0-only**

</div>
