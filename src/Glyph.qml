import QtQuick
import "Icons.js" as Icons
Image {
    property string glyph:"kyrina"
    property color ink:Desk.fg
    property int px:19
    width:px; height:px
    sourceSize.width:px*2; sourceSize.height:px*2
    source:glyph==="kyrina" ? Qt.resolvedUrl("kyrina-fastfetch.png") : Icons.url(glyph,ink.toString())
    fillMode:Image.PreserveAspectFit
}
