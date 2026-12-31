import QtQuick
import "Logic.js" as Logic
Surface {
    id:cal
    width:parent.width;height:275;color:Desk.card
    property int shift:0
    // Read the system date on every open and update at minute boundaries.
    property date clockNow:new Date()
    onVisibleChanged:if(visible){clockNow=new Date();shift=0}
    Timer {interval:30000;running:cal.visible;repeat:true;onTriggered:cal.clockNow=new Date()}
    readonly property date first:new Date(clockNow.getFullYear(),clockNow.getMonth()+shift,1)
    Column {
        anchors.fill:parent; anchors.margins:15; spacing:6
        Row {
            width:parent.width;spacing:4
            Txt {
                width:parent.width-116; height:36
                font.pixelSize:17;font.weight:Font.DemiBold
                text:Qt.locale(Desk.english?"en_US":"ru_RU").toString(cal.first,"MMMM yyyy")
            }
            Btn {glyph:"left";onClicked:cal.shift--}
            Btn {glyph:"time";tip:Desk.tr("Сегодня","Today");onClicked:cal.shift=0}
            Btn {glyph:"right";onClicked:cal.shift++}
        }
        Grid {
            width:parent.width;columns:7
            Repeater {
                model:Desk.english?["M","T","W","T","F","S","S"]:["Пн","Вт","Ср","Чт","Пт","Сб","Вс"]
                Txt {
                    required property string modelData
                    text:modelData;color:Desk.mute;width:parent.width/7;height:28;horizontalAlignment:Text.AlignHCenter;font.pixelSize:12
                }
            }
            Repeater {
                model:Logic.calendar(cal.first.getFullYear(),cal.first.getMonth())
                Item {
                    id:day
                    required property int modelData
                    readonly property bool current:cal.shift===0 && modelData===cal.clockNow.getDate()
                    width:parent.width/7;height:29
                    Rectangle {anchors.centerIn:parent;width:28;height:28;radius:14;color:Desk.accent;visible:day.current}
                    Txt {anchors.centerIn:parent;text:day.modelData||"";font.pixelSize:13;color:day.current?Desk.ink:Desk.fg}
                }
            }
        }
    }
}
