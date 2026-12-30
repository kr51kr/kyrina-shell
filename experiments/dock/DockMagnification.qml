// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import QtQuick.Controls

Item {
    id: dock
    width: 750
    height: 154
    property int iconSize: 52
    property real zoomFactor: 1.65
    property real influenceRadius: 135
    property int motionDuration: 190
    property bool reducedMotion: false
    property var apps: [
        { label: "Files", glyph: "▣", tint: "#56baf5" },
        { label: "Browser", glyph: "◉", tint: "#f68b57" },
        { label: "Chat", glyph: "✦", tint: "#8274f7" },
        { label: "Terminal", glyph: ">_", tint: "#333a5a" },
        { label: "Music", glyph: "♫", tint: "#ed6dbb" },
        { label: "Settings", glyph: "⚙", tint: "#8495b9" }
    ]
    signal activated(int index)

    // Stable cell centers; only the visual icon grows, so neighbors never jump.
    property real pointerX: -10000
    property bool pointerInside: false
    readonly property real cellWidth: iconSize + 20
    readonly property real dockWidth: apps.length * cellWidth + 32
    readonly property real leftEdge: (width - dockWidth) / 2
    function influence(center) {
        if (!pointerInside || reducedMotion) return 0
        var delta = Math.abs(pointerX - center)
        var t = Math.max(0, 1 - delta / influenceRadius)
        return t * t * (3 - 2 * t)
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: dock.dockWidth
        height: 80
        radius: 26
        color: "#b921284b"
        border.width: 1
        border.color: "#7b8db8"
    }
    Repeater {
        model: dock.apps
        delegate: Item {
            id: cell
            required property int index
            required property var modelData
            readonly property real centerX: dock.leftEdge + 16 + dock.cellWidth * (index + 0.5)
            readonly property real targetScale: 1 + (dock.zoomFactor - 1) * dock.influence(centerX)
            x: centerX - dock.cellWidth / 2
            y: dock.height - 74
            width: dock.cellWidth
            height: 66
            z: Math.round(targetScale * 100)
            Rectangle {
                id: tile
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 9
                width: dock.iconSize
                height: dock.iconSize
                radius: 15
                color: cell.modelData.tint
                transformOrigin: Item.Bottom
                scale: cell.targetScale
                Behavior on scale {
                    NumberAnimation {
                        duration: dock.reducedMotion ? 0 : dock.motionDuration
                        easing.type: Easing.OutCubic
                    }
                }
                Text {
                    anchors.centerIn: parent
                    text: cell.modelData.glyph
                    color: "white"
                    font.pixelSize: 27
                    font.bold: true
                }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: 4; height: 4; radius: 2; color: "#d8ddff"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: tile.top
                anchors.bottomMargin: 24
                text: cell.modelData.label
                color: "white"
                font.pixelSize: 12
                visible: dock.pointerInside && Math.abs(dock.pointerX - cell.centerX) < dock.cellWidth / 2
            }
        }
    }
    HoverHandler {
        id: hover
        onPointChanged: {
            dock.pointerX = point.position.x
        }
        onHoveredChanged: {
            dock.pointerInside = hovered
            if (!hovered) dock.pointerX = -10000
        }
    }
    TapHandler {
        onTapped: function(eventPoint) {
            var i = Math.floor((eventPoint.position.x - dock.leftEdge - 16) / dock.cellWidth)
            if (i >= 0 && i < dock.apps.length) dock.activated(i)
        }
    }
}
