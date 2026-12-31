import QtQuick
import "Build.js" as Build
Column {
    spacing:12
    Item {
        width:parent.width;height:166
        Backdrop {anchors.fill:parent;small:true}
        Surface {
            anchors.centerIn:parent;width:parent.width*.75;height:86
            optical:true;aspect:parent.width/parent.height
            crop:Qt.vector4d(x/parent.width,y/parent.height,width/parent.width,height/parent.height)
            Row {
                anchors.centerIn:parent;spacing:15
                Btn {
                    glyph:"";active:true;width:44;height:44
                    Image {anchors.centerIn:parent;width:27;height:27;fillMode:Image.PreserveAspectFit;source:Qt.resolvedUrl("kyrina-fastfetch.png")}
                    onClicked:Desk.set("liquid",!Desk.p.liquid)
                }
                Txt {text:Desk.hhmm;height:44;font.pixelSize:26;font.weight:Font.DemiBold}
                Glyph {glyph:"drop";px:25;ink:Desk.accent;anchors.verticalCenter:parent.verticalCenter}
            }
        }
    }
    Flip {field:"liquid";text:Desk.tr("Блики и стеклянные кромки","Glints and glass edges")}
    Flip {field:"blur";text:Desk.tr("Запрашивать размытие у композитора","Request compositor blur")}
    Flip {field:"follow";text:Desk.tr("Блик следует за мышью","Highlight follows the pointer")}
    Range {field:"shine";label:Desk.tr("Яркость бликов","Highlight strength");enabled:Desk.p.liquid}
    Range {field:"bend";visible:Build.shader;label:Desk.tr("Преломление обоев по краям","Wallpaper refraction");enabled:Desk.p.liquid}
    Range {field:"alpha";label:Desk.tr("Непрозрачность дока и панели","Dock and panel opacity");lo:25}
    Range {field:"layerAlpha";label:Desk.tr("Непрозрачность окон Kyrina","Kyrina window opacity");lo:45}
    Range {field:"dim";label:Desk.tr("Затемнение за окнами","Backdrop dimming");hi:75}
    Range {field:"radius";label:Desk.tr("Радиус углов","Corner radius");hi:42;unit:" px"}
    Flip {field:"contrast";text:Desk.tr("Отключить прозрачность оболочки","Reduce shell transparency")}
    Hint {text:Build.shader?Desk.tr("Шейдер собран. Края преломляют обои Kyrina. Размытие зависит от композитора.","Shader compiled. Edges refract Kyrina wallpapers. Blur depends on your compositor."):Desk.tr("Лёгкий режим. Для преломления установите qt6-shadertools и запустите fish bake.fish из папки оболочки.","Lightweight mode. For refraction install qt6-shadertools and run fish bake.fish in the shell directory.")}
}
