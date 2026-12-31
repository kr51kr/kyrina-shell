import QtQuick
import "Logic.js" as Logic
Column {
    id:quick;spacing:Desk.p.rowGap
    Item {
        width:parent.width;height:Math.max(132,Math.min(208,width*.31));clip:true
        Backdrop {anchors.fill:parent;small:true}
        Surface {
            width:Desk.p.position===1?parent.width-24:Math.min(28,Desk.p.size*.4)
            height:Desk.p.position===1?Math.min(26,Desk.p.size*.42):parent.height-22
            x:Desk.p.position===2?parent.width-width-12:12;y:10
            Image {anchors.centerIn:parent;width:18;height:18;fillMode:Image.PreserveAspectFit;source:Qt.resolvedUrl("kyrina-fastfetch.png")}
        }
        Column {
            anchors.centerIn:parent;spacing:3
            Txt {anchors.horizontalCenter:parent.horizontalCenter;color:"white";font.pixelSize:Math.min(54,22+Desk.p.clockSize*.18);font.weight:Font.Light;text:Desk.hhmm}
            Txt {anchors.horizontalCenter:parent.horizontalCenter;color:"white";text:Desk.names[Desk.index]+"    /    "+Wm.name+"    /    "+Desk.p.uiScale+"%";font.pixelSize:12}
        }
        Surface {
            visible:Desk.p.dock
            readonly property real s:Math.min(24,8+Desk.p.dockSize*.18)
            readonly property bool side:Desk.p.dockEdge===1
            width:side?s+10:4*s+28;height:side?4*s+28:s+10
            x:side?(Desk.p.position===2?10:parent.width-width-10):(parent.width-width)/2
            y:side?(parent.height-height)/2:parent.height-height-8
            Grid {
                anchors.centerIn:parent;spacing:6;columns:parent.side?1:4
                Repeater {
                    model:["apps","terminal","window","tune"]
                    Glyph {required property string modelData;glyph:modelData;px:Math.round(8+Desk.p.dockSize*.18);ink:Desk.fg}
                }
            }
        }
    }
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:Desk.names
            Btn {
                required property int index
                required property string modelData
                text:modelData;active:index===Desk.index;soft:!active;onClicked:Desk.choose(index)
            }
        }
        Btn {glyph:"fave";text:Desk.tr("Мои","Favorites")+"  "+Desk.stars.length;onClicked:Desk.catalog(-1,true)}
    }
    Section {text:Desk.tr("Размер интерфейса","Interface size")}
    Row {
        width:parent.width;spacing:7
        Repeater {
            model:["XS","S","M","L","XL"]
            Btn {
                required property int index
                required property string modelData
                width:(parent.width-28)/5;height:48
                text:modelData;active:Logic.sizeMatch(Desk.p,index);soft:!active
                tip:Logic.sizeBundle(index).uiScale+"%"
                onClicked:Desk.apply(Logic.sizeBundle(index))
            }
        }
    }
    Hint {text:Desk.tr("Меняет размеры панели, дока, часов, окон Kyrina и текста Fish. Стрелка вверху отменит весь набор.","Changes the panel, dock, clock, Kyrina windows and Fish text together. Use Undo to revert the whole set.")}
    Range {field:"uiScale";label:Desk.tr("Только окна Kyrina","Kyrina windows only")}
    Section {text:Desk.tr("Раскладка рабочего стола","Desktop layout")}
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:[Desk.tr("Сверху","Top bar"),Desk.tr("Слева","Left rail"),Desk.tr("Справа","Right rail")]
            Btn {required property string modelData;required property int index;text:modelData;glyph:"panel";soft:true;onClicked:Desk.apply(Logic.place(index))}
        }
    }
    Section {text:Desk.tr("Поверхности","Surface finish")}
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:["Liquid Glass",Desk.tr("Матовые","Frosted"),Desk.tr("Непрозрачные","Opaque")]
            Btn {required property string modelData;required property int index;text:modelData;glyph:"drop";soft:true;onClicked:Desk.apply(Logic.material(index))}
        }
    }
    Flip {field:"light";text:Desk.tr("Светлая тема","Light theme")}
    Flip {field:"autoHide";text:Desk.tr("Автоскрытие дока","Auto-hide dock")}
    Flow {
        width:parent.width;spacing:7
        Btn {glyph:"fish";soft:true;text:"Fish";onClicked:Desk.tab=10}
        Btn {glyph:"package";soft:true;text:Desk.tr("Программы и драйверы","Apps and drivers");onClicked:Desk.tab=11}
        Btn {glyph:"search";active:true;text:Desk.tr("Все параметры","All settings");onClicked:Desk.catalog(-1,false)}
    }
}
