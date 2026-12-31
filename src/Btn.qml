import QtQuick
import QtQuick.Controls
AbstractButton {
    id: button
    property string glyph:""
    property bool active:false
    property bool soft:false
    property string tip:""
    property int px:18
    readonly property color ink:active ? Desk.ink : (hovered||soft?Desk.accent:Desk.fg)
    implicitWidth:Math.max(34,inside.implicitWidth+(text?24:12))
    implicitHeight:36
    hoverEnabled:true
    focusPolicy:Qt.StrongFocus
    opacity:enabled?1:0.43
    Accessible.name:tip||text||glyph
    ToolTip {
        id:hint
        visible:button.hovered && button.tip.length>0
        delay:Math.max(0,Desk.p.tipDelay)
        width:Math.ceil(hintText.implicitWidth)+24
        height:Math.ceil(hintText.implicitHeight)+16
        x:Desk.p.position===2?-width-10:button.width+10
        y:Desk.p.position===1?button.height+10:(button.height-height)/2
        contentItem:Text {
            id:hintText
            text:button.tip
            wrapMode:Text.NoWrap
            color:Desk.fg
            font.pixelSize:12
        }
        background:Rectangle {radius:9;color:Desk.card;border.color:Desk.line}
    }
    scale:down?0.95:1
    Behavior on scale { NumberAnimation { duration:Desk.p.motion/2 } }
    background:Rectangle {
        radius:Math.min(Desk.p.radius, height/2,Desk.p.btnCurve)
        color:button.active?Desk.accent:button.hovered||button.soft?Desk.subtle:"transparent"
        border.width:button.visualFocus?2:0
        border.color:Desk.accent
        Behavior on color {ColorAnimation {duration:Desk.p.motion/2}}
    }
    contentItem:Item {
        Row {
            id:inside
            anchors.centerIn:parent
            spacing:7
            Glyph {visible:!!button.glyph;glyph:button.glyph;ink:button.ink;px:button.px;anchors.verticalCenter:parent.verticalCenter}
            Txt {visible:!!button.text;text:button.text;color:button.ink;font.pixelSize:13;font.weight:Font.DemiBold;anchors.verticalCenter:parent.verticalCenter}
        }
    }
}
