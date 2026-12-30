// SPDX-License-Identifier: GPL-3.0-only
pragma Singleton
import QtQuick

QtObject {
    id: motion
    // Standalone motion tokens for integration into Kyrina QML components.
    // Keep the shell's own saved profile as the source of truth when wiring this in.
    property bool reducedMotion: false
    property real speed: 1.0
    property real springiness: 0.55
    property string preset: "spring" // smooth, spring, elastic

    function duration(ms) {
        if (reducedMotion) return 0
        return Math.max(1, Math.round(ms / Math.max(0.25, Math.min(3, speed))))
    }
    function easingType() {
        if (reducedMotion || preset === "smooth") return Easing.InOutCubic
        if (preset === "elastic") return Easing.OutElastic
        return Easing.OutBack
    }
    function overshoot() {
        return 1.0 + Math.max(0, Math.min(1, springiness)) * 0.65
    }
}
