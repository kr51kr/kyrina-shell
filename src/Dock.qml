import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "Logic.js" as Logic
PanelWindow {
    id:dock
    readonly property bool side:Desk.p.dockEdge===1
    readonly property bool leftEdge:Desk.p.position===2
    readonly property var icons:{
        const entries=[{icon:"apps",title:Desk.tr("Приложения","Apps")},
            {icon:"terminal",title:"Kitty · Fish",key:"kyrina-terminal"},
            {icon:"window",title:Desk.tr("Все окна","All windows")}]
        for(const app of Desk.pins)entries.push({app:app,key:Wm.group(app.id),title:app.name})
        const groups=[]
        for(const win of Wm.windows){
            const app=Desk.entryFor(win.app)
            const key=Wm.group(app?.id || win.app)||"window-"+win.id
            const pinned=entries.find(x=>x.key===key)
            // Pinned apps stay usable even if their window is on another monitor.
            if(Desk.p.localDock && win.output!==screen?.name && !pinned)continue
            let item=pinned || groups.find(x=>x.key===key)
            if(!item){
                if(!Desk.p.runningApps)continue
                const app=Desk.entryFor(win.app)
                item={app:app,live:true,key:key,title:app?.name||win.app||win.title,appId:win.app}
                groups.push(item)
            }
            if(!item.windows)item.windows=[]
            item.windows.push(win)
        }
        const cap=Math.max(0,Math.floor((extent-52)/(28+gap))-entries.length-1)
        return entries.concat(groups.slice(0,Math.min(cap,Desk.p.runningLimit)),[{icon:"tune",title:Desk.tr("Настройки","Settings")}])
    }
    readonly property int n:icons.length
    readonly property int inset:Desk.p.dockInset
    readonly property int trigger:Desk.p.dockHot
    readonly property int gap:Desk.p.dockSpace
    readonly property int extent:side?(screen?.height ?? 768):(screen?.width ?? 1366)
    readonly property int sz:Math.max(18,Math.min(Desk.p.dockSize,Math.floor((extent-80-gap*(n-1))/n)))
    readonly property int depth:sz+24+Math.ceil(Desk.p.zoom*sz/100)
    readonly property int length:n*sz+(n-1)*gap+34
    property int hoverIndex:-1
    // Continuous macOS-like magnification follows the cursor, not just the hovered cell.
    property real hoverCoordinate:-10000
    property bool magnifyActive:false
    readonly property real magnifyRadius:Math.max(sz+gap, (sz+gap)*2.35)
    onIconsChanged:{hoverIndex=-1;hoverCoordinate=-10000;magnifyActive=false}
    Component.onCompleted:dockEntrance.start()
    ParallelAnimation {
        id:dockEntrance
        NumberAnimation {target:body;property:"opacity";from:0;to:1;
            duration:Math.max(160,Desk.p.motion);easing.type:Easing.OutCubic}
        NumberAnimation {target:body;property:"scale";from:0.94;to:1;
            duration:Math.max(160,Desk.p.motion);easing.type:Easing.OutCubic}
    }
    property bool revealed:false
    readonly property bool raised:!Desk.p.autoHide || revealed
    color:"transparent"
    visible:Desk.p.dock
    readonly property Region frosting:Region {item:body;radius:Math.round(body.radius)}
    BackgroundEffect.blurRegion:Desk.p.blur && !Desk.p.contrast && raised ? frosting : null
    WlrLayershell.namespace:"kyrina-dock"
    anchors {bottom:!dock.side;left:dock.side&&dock.leftEdge;right:dock.side&&!dock.leftEdge}
    implicitWidth:side?depth+inset+1:length
    implicitHeight:side?length:depth+inset+1
    exclusiveZone:Desk.p.reserve&&!Desk.p.autoHide?sz+25+inset:0
    mask:Region {item:hot}
    HoverHandler {id:boundary; onHoveredChanged:{if(hovered){hide.stop();dock.revealed=true}else hide.restart()}}
    Timer {id:hide;interval:Desk.p.dockHideMs;onTriggered:if(!boundary.hovered)dock.revealed=false}
    Item {
        id:hot
        width:dock.side&&!dock.raised?dock.trigger:parent.width
        height:!dock.side&&!dock.raised?dock.trigger:parent.height
        x:dock.side&&!dock.leftEdge?parent.width-width:0
        y:dock.side?0:parent.height-height
        HoverHandler {
            onHoveredChanged:{
                if(hovered){hide.stop();dock.revealed=true}
                else hide.restart()
            }
        }
    }
    Surface {
        id:body
        optical:true
        readonly property real sw:Math.max(1,dock.screen?.width||1920)
        readonly property real sh:Math.max(1,dock.screen?.height||1080)
        aspect:sw/sh
        crop:Qt.vector4d((dock.side?(dock.leftEdge?dock.inset:sw-width-dock.inset):(sw-width)/2)/sw,(dock.side?(sh-height)/2:sh-height-dock.inset)/sh,width/sw,height/sh)
        width:dock.side?dock.sz+22:dock.length
        height:dock.side?dock.length:dock.sz+22
        x:!dock.side?0:dock.leftEdge?(dock.raised?dock.inset:dock.trigger-width):(dock.raised?parent.width-width-dock.inset:parent.width-dock.trigger)
        y:dock.side?0:(dock.raised?parent.height-height-dock.inset:parent.height-dock.trigger)
        Behavior on x {NumberAnimation{duration:Desk.p.motion;easing.type:Easing.OutCubic}}
        Behavior on y {NumberAnimation{duration:Desk.p.motion;easing.type:Easing.OutCubic}}
        HoverHandler {
            id:macHover
            onPointChanged:{
                dock.hoverCoordinate=dock.side?point.position.y:point.position.x
                dock.magnifyActive=true
            }
            onHoveredChanged:{
                dock.magnifyActive=hovered
                if(!hovered)dock.hoverCoordinate=-10000
            }
        }
        Repeater {
            model:dock.icons
            Item {
                id:icon
                required property int index
                required property var modelData
                readonly property real iconCenter:17+index*(dock.sz+dock.gap)+dock.sz/2
                readonly property real proximity:{
                    if(!dock.magnifyActive)return 0
                    const t=Math.max(0,1-Math.abs(dock.hoverCoordinate-iconCenter)/dock.magnifyRadius)
                    return t*t*(3-2*t)
                }
                readonly property real offset:proximity*dock.sz*Desk.p.zoom/200
                width:dock.sz;height:width
                x:dock.side?11:17+index*(width+dock.gap)
                y:dock.side?17+index*(height+dock.gap):11
                z:hover.hovered?3:1
                ToolTip {
                    id:dockTip
                    visible:hover.hovered && Desk.p.names
                    delay:Math.max(0,Desk.p.tipDelay)
                    x:(icon.width-width)/2
                    y:dock.side?(icon.height-height)/2:-height-12
                    width:Math.max(96,tooltipLabel.implicitWidth+24)
                    contentItem:Text {
                        id:tooltipLabel
                        text:icon.modelData.title+(icon.modelData.windows?.length?"  ·  "+icon.modelData.windows.length:"")
                        wrapMode:Text.NoWrap
                        color:Desk.fg;font.pixelSize:12
                    }
                    background:Rectangle {radius:9;color:Desk.card;border.color:Desk.line}
                }
                Item {
                    width:parent.width;height:width
                    scale:1+icon.proximity*Desk.p.zoom/100
                    x:dock.side?icon.offset*(dock.leftEdge?1:-1):0
                    y:dock.side?0:-icon.offset
                    Behavior on scale {NumberAnimation{duration:Math.max(90,Desk.p.motion);easing.type:Easing.OutCubic}}
                    Behavior on x {NumberAnimation{duration:Desk.p.motion}}
                    Behavior on y {NumberAnimation{duration:Desk.p.motion}}
                    Image {
                        anchors.fill:parent
                        visible:!!icon.modelData.app || !!icon.modelData.live
                        source:icon.modelData.app?Quickshell.iconPath(icon.modelData.app.icon||icon.modelData.app.id,"application-x-executable"):icon.modelData.live?Desk.windowIcon(icon.modelData.appId):""
                        sourceSize.width:128;sourceSize.height:128
                    }
                    Rectangle {
                        visible:!icon.modelData.app&&!icon.modelData.live;anchors.fill:parent
                        color:icon.index===0?Desk.accent:icon.index===1?"#211e33":Desk.subtle
                        radius:width*Desk.p.dockRound/100
                        Glyph {
                            visible:icon.index!==0
                            anchors.centerIn:parent;glyph:icon.modelData.icon||"apps";px:Math.round(parent.width*.56)
                            ink:icon.index===1?"#d9ceff":Desk.accent
                        }
                        Image {
                            visible:icon.index===0
                            anchors.centerIn:parent;width:parent.width*.78;height:width
                            fillMode:Image.PreserveAspectFit
                            source:Qt.resolvedUrl("kyrina-fastfetch.png")
                        }
                    }
                }
                Rectangle {
                    visible:Desk.p.markers&&!!icon.modelData.windows?.length
                    readonly property bool active:icon.modelData.windows?.some(w=>w.focused)??false
                    color:active?Desk.accent:Desk.mute;radius:3
                    opacity:active?1:0.65
                    width:!dock.side&&active?Desk.p.markerLength:Desk.p.markerWidth;height:dock.side&&active?Desk.p.markerLength:Desk.p.markerWidth
                    Behavior on width {NumberAnimation{duration:Math.max(120,Desk.p.motion);easing.type:Easing.OutCubic}}
                    Behavior on height {NumberAnimation{duration:Math.max(120,Desk.p.motion);easing.type:Easing.OutCubic}}
                    Behavior on color {ColorAnimation{duration:Math.max(120,Desk.p.motion)}}
                    Behavior on opacity {NumberAnimation{duration:Math.max(120,Desk.p.motion)}}
                    x:dock.side?(dock.leftEdge?-7:parent.width+3):(parent.width-width)/2
                    y:dock.side?(parent.height-height)/2:parent.height+3
                }
                HoverHandler {
                    id:hover
                    onHoveredChanged:{
                        if(hovered){dock.hoverIndex=icon.index;hide.stop();dock.revealed=true}
                        else if(dock.hoverIndex===icon.index)dock.hoverIndex=-1
                    }
                }
                MouseArea {
                    anchors.fill:parent
                    acceptedButtons:Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onClicked:function(mouse){
                        if(mouse.button===Qt.RightButton){
                            if(icon.modelData.app){dock.hoverIndex=-1;Desk.pin(icon.modelData.app)}
                            return
                        }
                        if(mouse.button===Qt.MiddleButton){
                            if(icon.index===1)Desk.terminal()
                            else if(icon.modelData.app)Desk.runApp(icon.modelData.app,true)
                            return
                        }
                        if(icon.modelData.windows?.length)Wm.cycle(icon.modelData.windows)
                        else if(icon.modelData.app)Desk.runApp(icon.modelData.app)
                        else if(icon.modelData.live)Wm.cycle(icon.modelData.windows)
                        else if(icon.index===2)Desk.show("windows",dock.screen)
                        else if(icon.index===1)Desk.terminal()
                        else Desk.show(icon.index===0?"apps":"settings",dock.screen)
                    }
                }
            }
        }
    }
}
