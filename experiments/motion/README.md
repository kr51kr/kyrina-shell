# Kyrina Motion Lab — experimental module

This folder contains a **standalone, unintegrated** Qt Quick motion prototype for Kyrina.

## Contents

- `Motion.qml` — shared duration, easing and reduced-motion tokens.
- `qmldir` — singleton registration.
- `MotionLab.qml` — example of workspace indicator motion, expandable panel, presets.

## Try

On an Arch machine with Qt 6 Quick and Qt Quick Controls installed:

```sh
cd experiments/motion
qml6 MotionLab.qml
```

Depending on the Arch packaging, the executable may be `/usr/lib/qt6/bin/qml` rather than `qml6`.

## Integration checklist

1. Connect Motion properties to the existing Kyrina per-profile settings store.
2. Apply transitions to Quickshell panels, overlays, launchers, and dock components.
3. Keep Hyprland window/workspace animation configuration **separate** from QML component animation.
4. Respect reduced motion and limit expensive shader work.
5. Test on a real Wayland session, including multi-monitor and different refresh rates.

This is a prototype, not a tested feature in the 0.5.2 installer.
