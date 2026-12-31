import QtQuick
import "Scene.js" as Scene
Item {
    id: wall
    property int variant:Desk.p.wallpaper
    property string file:Desk.p.photo
    property bool small:false
    clip:true
    onVariantChanged:if(canvas)canvas.requestPaint()
    Canvas {
        id:canvas
        anchors.fill:parent
        onWidthChanged:requestPaint()
        onHeightChanged:requestPaint()
        onPaint:{
            const c=getContext("2d")
            c.reset()
            if(wall.variant>=5)Scene.silk(c,width,height,wall.variant,wall.small)
            else Scene.draw(c,width,height,wall.variant<3?wall.variant:0,wall.small)
        }
    }
    Image {
        anchors.fill:parent
        source:wall.variant===3?wall.file:
            (wall.variant===4 && wall.small ? Desk.externalWallpaper : "")
        fillMode:[Image.PreserveAspectCrop,Image.PreserveAspectFit,Image.Stretch][Desk.p.photoFill]
        asynchronous:true
        sourceSize.width:Math.max(1,Math.round(width*1.25))
        opacity:status===Image.Ready?1:0
        Behavior on opacity {NumberAnimation{duration:Desk.p.motion}}
    }
    Rectangle {anchors.fill:parent;color:Desk.accent;opacity:Desk.p.wallTint/100}
    Rectangle {anchors.fill:parent;color:"black";opacity:wall.small?0:Desk.p.shade/100}
}
