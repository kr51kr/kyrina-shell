// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import QtQuick.Controls

Rectangle {
    width: 900
    height: 320
    color: "#12142c"
    gradient: Gradient {
        GradientStop { position: 0; color: "#181b40" }
        GradientStop { position: 1; color: "#44336d" }
    }
    Text {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 30
        text: "KYRINA · Dock Magnification"
        font.pixelSize: 22
        color: "white"
    }
    DockMagnification {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
    }
    Row {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 22
        spacing: 8
        CheckBox {
            text: "Reduced motion"
            onToggled: dock.reducedMotion = checked
        }
    }
}
