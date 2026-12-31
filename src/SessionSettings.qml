import QtQuick
import Quickshell
Column {
    spacing:12
    Row {
        spacing:10
        Glyph {glyph:"display";ink:Desk.accent}
        Txt {text:Wm.name+"   /   "+(Wm.ready?Wm.output:Desk.tr("подключение…","connecting…"));color:Desk.accent}
    }
    Hint {text:Wm.issue;visible:!!Wm.issue}
    Flow {
        width:parent.width;spacing:8
        Btn {soft:true;glyph:"window";text:Desk.tr("Управление окнами","Manage windows");onClicked:Desk.show("windows",Desk.owner)}
        Btn {visible:Wm.niri;soft:true;glyph:"grid";text:Desk.tr("Обзор Niri","Niri overview");onClicked:{Desk.dismiss();Wm.perform("overview")}}
    }
    Section {text:Desk.tr("Основная оболочка","Primary shell")}
    Hint {text:Desk.tr("Сделать Kyrina панелью по умолчанию при входе в Hyprland или Niri. Настройки других панелей не удаляются. Перед изменением создаётся резервная копия.","Make Kyrina the default panel at compositor login. Existing panel entries are preserved, and a backup is created.")}
    Btn {
        glyph:"";soft:true
        Image {anchors.left:parent.left;anchors.leftMargin:8;anchors.verticalCenter:parent.verticalCenter;
            width:18;height:18;fillMode:Image.PreserveAspectFit;source:Qt.resolvedUrl("kyrina-fastfetch.png")}
        text:Desk.tr("Сделать Kyrina основной","Make Kyrina primary")
        onClicked:Quickshell.execDetached(["kitty","fish",Quickshell.env("HOME")+"/.local/share/kyrina/kyrina-primary.fish"])
    }
    Section {text:Desk.tr("Уведомления","Notifications")}
    Flip {field:"osd";text:Desk.tr("Индикаторы звука и яркости","Volume and brightness indicators")}
    Hint {text:Desk.tr("Включайте приём, если не используете Mako, Dunst или другой сервис уведомлений. До 40 сообщений хранятся в памяти сеанса.","Enable if you do not use Mako, Dunst or another notification daemon. Up to 40 messages stay in session memory.")}
    Btn {
        glyph:"bell";active:Desk.receive;soft:!active
        text:Desk.receive?Desk.tr("Отключить приём","Disable notifications"):Desk.tr("Принимать уведомления","Receive notifications")
        onClicked:Desk.receive=!Desk.receive
    }
    Flip {field:"quiet";visible:Desk.receive;text:Desk.tr("Не беспокоить","Do not disturb")}
    Range {field:"notifyTime";visible:Desk.receive;label:Desk.tr("Длительность баннера","Banner duration");lo:2;hi:15;unit:Desk.tr(" с"," s")}
    Section {text:Desk.tr("Таймер фокуса","Focus timer")}
    Flip {field:"showTimer";text:Desk.tr("Показывать таймер в центре управления","Show timer in controls")}
    Range {field:"focusMinutes";label:Desk.tr("Работа","Focus");lo:5;hi:90;step:5;unit:Desk.tr(" мин"," min")}
    Range {field:"breakMinutes";label:Desk.tr("Отдых","Break");lo:1;hi:30;unit:Desk.tr(" мин"," min")}
    Hint {text:Desk.tr("Новая длительность применяется со следующего запуска таймера.","Duration changes apply to the next timer.")}
}
