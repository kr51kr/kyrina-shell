import QtQuick
import Quickshell
import Quickshell.Wayland
import QtQuick.Controls
import Quickshell.Services.SystemTray
PanelWindow {
    id:bar
    readonly property bool vertical:Desk.p.position!==1
    readonly property bool fromRight:Desk.p.position===2
    readonly property int unit:Desk.p.size
    readonly property int extent:vertical?height:width
    readonly property int gap:Desk.p.gap
    readonly property int inside:unit-8
    readonly property int cell:Math.max(24,Desk.p.dotWide+5)
    readonly property int slots:Math.min(Desk.p.count,Math.max(1,Math.floor((extent-3*unit-136)/(cell+Desk.p.stripGap))))
    readonly property var desks:Wm.strip(screen,slots)
    color:"transparent"
    readonly property Region frosting:Region {item:rail;radius:Math.round(rail.radius)}
    BackgroundEffect.blurRegion:Desk.p.blur && !Desk.p.contrast ? frosting : null
    WlrLayershell.namespace:"kyrina-bar"
    anchors {top:true;bottom:bar.vertical;left:!bar.fromRight;right:!bar.vertical||bar.fromRight}
    margins {top:bar.gap;bottom:bar.gap;left:bar.gap;right:bar.gap}
    implicitWidth:unit
    implicitHeight:unit
    exclusiveZone:unit+Math.round(gap*.6)
    function panel(page){Desk.show(page,screen)}
    Component.onCompleted:barEntrance.start()
    ParallelAnimation {
        id:barEntrance
        NumberAnimation {targets:[rail,head,tail];property:"opacity";from:0;to:1;
            duration:Math.max(160,Desk.p.motion);easing.type:Easing.OutCubic}
        NumberAnimation {targets:[railSlide,headSlide,tailSlide];property:"y";
            from:bar.vertical?0:-bar.unit;to:0;duration:Math.max(160,Desk.p.motion);
            easing.type:Easing.OutCubic}
        NumberAnimation {targets:[railSlide,headSlide,tailSlide];property:"x";
            from:bar.vertical?(bar.fromRight?bar.unit:-bar.unit):0;to:0;
            duration:Math.max(160,Desk.p.motion);easing.type:Easing.OutCubic}
    }
    component Strip:Grid {
        // Only constrain the fixed axis; zeros forced a 0-cell grid at startup.
        columns:bar.vertical?1:-1
        rows:bar.vertical?-1:1
        flow:bar.vertical?Grid.TopToBottom:Grid.LeftToRight
        verticalItemAlignment:Grid.AlignVCenter
        horizontalItemAlignment:Grid.AlignHCenter
        spacing:Desk.p.stripGap
    }
    Surface {id:rail;anchors.fill:parent
        transform:Translate {id:railSlide}
        optical:true
        readonly property real sw:Math.max(1,bar.screen?.width||1920)
        readonly property real sh:Math.max(1,bar.screen?.height||1080)
        aspect:sw/sh
        crop:Qt.vector4d((bar.gap+(bar.fromRight?sw-width-2*bar.gap:0))/sw,(bar.gap)/sh,width/sw,height/sh)
    }
    Strip {
        id:head
        transform:Translate {id:headSlide}
        x:4;y:4
        Btn {
            width:bar.unit-10;height:width
            glyph:"";active:true;px:23;tip:Desk.tr("Приложения Kyrina","Kyrina applications")
            Image { anchors.centerIn:parent; width:27;height:27;fillMode:Image.PreserveAspectFit;source:Qt.resolvedUrl("kyrina-fastfetch.png") }
            onClicked:bar.panel("apps")
        }
        Btn {
            visible:Desk.p.showWindows
            width:bar.unit-10;height:width;glyph:"window";soft:true
            tip:Desk.tr("Окна и столы","Windows and workspaces")
            onClicked:bar.panel("windows")
            TapHandler {acceptedButtons:Qt.RightButton;onTapped:if(Wm.niri)Wm.perform("overview")}
        }
        Item {width:bar.vertical?1:8;height:bar.vertical?8:1}
        Repeater {
            model:bar.desks
            Rectangle {
                id:w
                required property int index
                required property var modelData
                readonly property int number:modelData.num
                readonly property bool current:modelData.active && (!modelData.output || modelData.output===bar.screen?.name)
                ToolTip.visible:false
                // Workspace hints are disabled in the narrow bar; the standard ToolTip
                // inherited the 40px cell width and wrapped into vertical text.
                width:bar.vertical?bar.inside:bar.cell;height:bar.vertical?bar.cell:bar.inside
                radius:11;color:hover.hovered?Desk.card:"transparent"
                Rectangle {
                    visible:Desk.p.dots
                    anchors.centerIn:parent
                    width:w.current && !bar.vertical?Desk.p.dotWide:Desk.p.dotSmall
                    height:w.current && bar.vertical?Desk.p.dotWide:Desk.p.dotSmall
                    color:w.modelData.urgent?"#ff907b":w.current?Desk.accent:w.modelData.used?Desk.mute:Desk.alphaColor(Desk.mute,Desk.p.dotIdle/100)
                    radius:Math.min(width,height)/2
                    scale:w.current?1.12:0.82
                    Behavior on scale {NumberAnimation{duration:Math.max(120,Desk.p.motion);easing.type:Easing.OutBack}}
                    Behavior on color {ColorAnimation{duration:Math.max(120,Desk.p.motion)}}
                    Behavior on width {NumberAnimation{duration:Math.max(120,Desk.p.motion);easing.type:Easing.InOutCubic}}
                    Behavior on height {NumberAnimation{duration:Math.max(120,Desk.p.motion);easing.type:Easing.InOutCubic}}
                }
                Txt {
                    visible:!Desk.p.dots; anchors.centerIn:parent;text:w.number
                    font.weight:w.current?Font.Bold:Font.Medium
                    color:w.modelData.urgent?"#ff907b":w.current?Desk.accent:w.modelData.used?Desk.fg:Desk.mute
                }
                HoverHandler{id:hover}
                TapHandler {onTapped:Wm.perform("workspace",w.modelData.id)}
            }
        }
    }
    Txt {
        visible:!bar.vertical && Desk.p.windowTitle && width>24
        width:Math.max(0,bar.width-head.width-tail.width-50)
        anchors.left:head.right;anchors.leftMargin:16;anchors.verticalCenter:parent.verticalCenter
        horizontalAlignment:Text.AlignHCenter;font.pixelSize:Desk.p.titleFont;text:Wm.title(bar.screen);color:Desk.mute
    }
    Item {
        id:tail
        transform:Translate {id:tailSlide}
        width:bar.vertical?bar.inside:Math.min(content.width,Math.max(0,bar.extent-head.width-24))
        height:bar.vertical?Math.min(content.height,Math.max(0,bar.extent-head.height-24)):bar.inside
        x:bar.width-width-4;y:bar.height-height-4;clip:true
        Strip {
            id:content
            anchors.right:parent.right;anchors.bottom:parent.bottom
            Repeater {
                model:Desk.p.order
                Item {
                    id:area
                    required property string modelData
                    readonly property bool enabledBlock:({
                        clock:Desk.p.clock,song:Desk.p.music && !!Desk.player,status:Desk.p.stats,
                        battery:Desk.p.power && Desk.sys.battery>=0,tray:Desk.p.tray && trayList.count>0
                    })[modelData]??false
                    visible:enabledBlock
                    width:bar.vertical?bar.inside:cluster.implicitWidth
                    height:bar.vertical?cluster.implicitHeight:bar.inside
                    Strip {
                        id:cluster;anchors.centerIn:parent
                        Txt {
                            visible:area.modelData==="clock"
                            readonly property string clockText:Desk.running?Desk.countdown:Desk.p.barSeconds?Desk.withSeconds:Desk.hhmm
                            text:bar.vertical?clockText.split(":").join("\n").replace(" ","\n"):clockText
                            color:Desk.running?Desk.accent:Desk.fg
                            horizontalAlignment:Text.AlignHCenter
                            font.weight:Font.DemiBold
                            font.pixelSize:bar.vertical?Math.min(Desk.p.barClockFont,Math.floor(bar.inside*.48)):Desk.p.barClockFont
                            TapHandler {onTapped:bar.panel("hub")}
                        }
                        Btn {
                            visible:area.modelData==="song";glyph:Desk.player?.isPlaying?"pause":"play"
                            tip:Desk.player?.trackTitle||"";soft:true;width:Math.min(bar.inside,34);height:width
                            onClicked:Desk.player?.togglePlaying()
                        }
                        Btn {
                            visible:area.modelData==="status";glyph:Desk.sound?.muted?"quiet":"audio"
                            width:Math.min(bar.inside,34);height:width
                            tip:Desk.sound?Math.round(Desk.sound.volume*100)+"%":"PipeWire"
                            onClicked:bar.panel("hub")
                            WheelHandler {onWheel:e=>{if(Desk.sound)Desk.volume(Desk.sound.volume+Math.sign(e.angleDelta.y)*Desk.p.volumeStep/100)}}
                        }
                        Txt {
                            visible:area.modelData==="battery"
                            text:Desk.sys.battery+"%";font.pixelSize:12
                            color:Desk.sys.battery<Desk.p.batteryWarn?"#fb856d":Desk.mute
                        }
                        Repeater {
                            id:trayList
                            model:area.modelData==="tray" && Desk.p.tray ? SystemTray.items : null
                            delegate:Item {
                                required property var modelData
                                width:Desk.p.traySize+5;height:width
                                Image {anchors.centerIn:parent;width:Desk.p.traySize;height:width;source:parent.modelData.icon;sourceSize.width:width*2;sourceSize.height:height*2}
                                function menu(){
                                    if(modelData.hasMenu) {
                                        const point=mapToItem(bar.contentItem,0,height)
                                        modelData.display(bar,point.x,point.y)
                                    }
                                }
                                TapHandler {onTapped:parent.modelData.onlyMenu?parent.menu():parent.modelData.activate()}
                                TapHandler {acceptedButtons:Qt.RightButton;onTapped:parent.menu()}
                            }
                        }
                    }
                }
            }
            Btn {
                visible:Desk.receive && Desk.notices.length>0
                width:bar.inside;height:width;glyph:"bell";active:!Desk.p.quiet
                tip:String(Desk.notices.length)
                onClicked:bar.panel("hub")
                TapHandler {acceptedButtons:Qt.RightButton;onTapped:Desk.set("quiet",!Desk.p.quiet)}
            }
            Btn {
                visible:Desk.p.layout && Wm.niri && !!Wm.keyboard
                width:bar.inside;height:width;text:Wm.keyboard.substring(0,2).toUpperCase()
                tip:Wm.keyboard;onClicked:Wm.perform("layout")
            }
            Btn {
                id:gear
                width:bar.inside;height:width;glyph:"tune";soft:true
                tip:Desk.tr("Центр управления · ПКМ — настройки","Controls · right-click for settings")
                onClicked:bar.panel("hub")
                TapHandler {acceptedButtons:Qt.RightButton;onTapped:bar.panel("settings")}
            }
        }
    }
    WheelHandler {
        target:null
        onWheel:e=>{if(!tail.contains(tail.mapFromItem(bar.contentItem,e.x,e.y)))Wm.scroll(bar.screen,(e.angleDelta.y>0?-1:1)*(Desk.p.reverseScroll?-1:1))}
    }
}
