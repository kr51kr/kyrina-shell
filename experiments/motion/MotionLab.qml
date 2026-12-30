// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "."

Rectangle {
    id: root
    width: 720
    height: 450
    radius: 22
    color: "#101327"
    property int selected: 0
    property bool panelOpen: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 28
        spacing: 20
        Text { text: "KYRINA  /  Motion Lab"; color: "#e9e6ff"; font.pixelSize: 25; font.bold: true }
        Text { text: "Standalone preview — not connected to the installed shell"; color: "#a9acc8" }
        RowLayout {
            spacing: 14
            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    width: 64; height: 46; radius: 13
                    color: root.selected === index ? "#8063f5" : "#262b49"
                    border.color: root.selected === index ? "#c1aaff" : "#41486b"
                    Behavior on color { ColorAnimation { duration: Motion.duration(240) } }
                    Text { anchors.centerIn: parent; text: index + 1; color: "white"; font.pixelSize: 18 }
                    MouseArea { anchors.fill: parent; onClicked: root.selected = index }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 105
            radius: 20
            color: "#242943"
            clip: true
            Rectangle {
                x: root.selected * (parent.width - width) / 3
                y: 12
                width: 85; height: 80; radius: 18
                color: "#9d79ff"
                Behavior on x {
                    NumberAnimation {
                        duration: Motion.duration(420)
                        easing.type: Motion.easingType()
                        easing.overshoot: Motion.overshoot()
                    }
                }
            }
        }
        RowLayout {
            spacing: 12
            Button { text: root.panelOpen ? "Close panel" : "Open panel"; onClicked: root.panelOpen = !root.panelOpen }
            ComboBox {
                model: ["smooth", "spring", "elastic"]
                onActivated: Motion.preset = currentText
                Component.onCompleted: currentIndex = 1
            }
            CheckBox {
                text: "Reduced motion"
                checked: Motion.reducedMotion
                onToggled: Motion.reducedMotion = checked
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.panelOpen ? 82 : 0
            opacity: root.panelOpen ? 1 : 0
            radius: 16
            color: "#39345e"
            clip: true
            Behavior on Layout.preferredHeight { NumberAnimation { duration: Motion.duration(330); easing.type: Easing.InOutCubic } }
            Behavior on opacity { NumberAnimation { duration: Motion.duration(240) } }
            Text { anchors.centerIn: parent; text: "Liquid Glass panel transition"; color: "white" }
        }
        Item { Layout.fillHeight: true }
    }
}
