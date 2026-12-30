# Kyrina Dock Magnification (experimental)

A standalone **macOS-inspired dock hover animation** for Qt Quick.

- The hovered icon grows up to **1.65×**.
- Neighboring icons grow progressively less using a smooth falloff.
- The visual bottom edge remains anchored to the dock.
- Hover-out smoothly restores icon sizes.
- Hover labels, configurable magnification and reduced-motion support.
- This demo uses placeholder icons; connect the real Kyrina app model and launch actions during integration.

Run from this directory with the Qt 6 QML runner (e.g. `qml6 DockPreview.qml` or `/usr/lib/qt6/bin/qml DockPreview.qml`).

**Not yet integrated into the production Kyrina Dock.qml.** The prototype is untested on real Hyprland.
