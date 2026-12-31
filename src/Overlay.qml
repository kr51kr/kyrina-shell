import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    id:popupRoot
    // Imperative visibility breaks the loop between PanelWindow.screen and visible.
    property bool activeHere:false
    function syncVisibility(){
        const belongs=Boolean(Desk.owner && popupRoot.screen &&
            Desk.owner.name===popupRoot.screen.name && Desk.page!=="")
        if(activeHere!==belongs)activeHere=belongs
    }
    Component.onCompleted:Qt.callLater(syncVisibility)
    onScreenChanged:Qt.callLater(syncVisibility)
    readonly property bool options:Desk.page==="settings"
    readonly property real zoom:Desk.p.uiScale/100
    readonly property bool apps:Desk.page==="apps"
    readonly property bool hub:Desk.page==="hub"
    anchors {top:true;bottom:true;left:true;right:true}
    visible:activeHere
    exclusionMode:ExclusionMode.Ignore
    readonly property Region frosting:Region {item:sheet;radius:Math.round(sheet.radius)}
    BackgroundEffect.blurRegion:Desk.p.blur && !Desk.p.contrast ? frosting : null
    WlrLayershell.namespace:"kyrina-overlay"
    WlrLayershell.layer:WlrLayer.Overlay
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
    color:"transparent"
    function refresh(){
        if(!activeHere)return
        pop.stop()
        sheet.opacity=0
        sheet.scale=.965
        sheetSlide.y=-46
        pop.start()
        if(apps)finder.reset()
        else if(Desk.page==="windows")atlas.reset()
        else focusRoot.forceActiveFocus()
    }
    onVisibleChanged:if(visible)Qt.callLater(refresh)
    Connections {
        target:Desk
        function onPageChanged(){
            Qt.callLater(function(){
                popupRoot.syncVisibility()
                if(popupRoot.activeHere)popupRoot.refresh()
            })
        }
        function onOwnerChanged(){Qt.callLater(popupRoot.syncVisibility)}
    }
    ParallelAnimation {
        id:pop
        NumberAnimation {target:sheet;property:"scale";to:1;duration:Desk.p.motion;easing.type:Easing.OutCubic}
        NumberAnimation {target:sheet;property:"opacity";to:1;duration:Desk.p.motion*.8}
        NumberAnimation {target:sheetSlide;property:"y";to:0;duration:Math.max(1,Desk.p.motion);easing.type:Easing.OutCubic}
    }
    FocusScope {
        id:focusRoot
        anchors.fill:parent;focus:true
        Keys.onEscapePressed:Desk.dismiss()
        Rectangle {
            anchors.fill:parent;color:Desk.alphaColor(Qt.rgba(.025,.025,.06,1),Desk.p.dim/100)
            MouseArea {anchors.fill:parent;onClicked:Desk.dismiss()}
        }
        Surface {
            id:sheet
            transform:Translate {id:sheetSlide;y:0}
        optical:true
        readonly property real sw:Math.max(1,popupRoot.screen?.width||1920)
        readonly property real sh:Math.max(1,popupRoot.screen?.height||1080)
        aspect:sw/sh
        crop:Qt.vector4d((x)/sw,(y)/sh,width/sw,height/sh)
            width:Math.min(popupRoot.width-32,(popupRoot.hub?Desk.p.hubWidth:popupRoot.apps?Desk.p.searchWidth:popupRoot.options?Desk.p.settingsWidth:930)*popupRoot.zoom)
            height:Math.min(popupRoot.height-48,(popupRoot.hub?825:popupRoot.apps?560:popupRoot.options?Desk.p.settingsHeight:746)*popupRoot.zoom)
            x:popupRoot.hub?((Desk.p.hubSide===1||(Desk.p.hubSide===0&&Desk.p.position===0))?18:parent.width-width-18):(parent.width-width)/2
            y:popupRoot.hub?18:(parent.height-height)/2
            color:Desk.solid
            MouseArea {anchors.fill:parent}
            Item {
                id:scaled
                readonly property real ratio:Math.max(.45,Math.min(popupRoot.zoom,
                    sheet.width/(popupRoot.hub?384:popupRoot.apps?475:530),
                    sheet.height/(popupRoot.hub?310:popupRoot.apps?360:440)))
                transformOrigin:Item.TopLeft
                scale:ratio
                width:sheet.width/ratio;height:sheet.height/ratio
            Launcher {
                id:finder
                visible:popupRoot.apps;monitor:popupRoot.screen
                anchors.fill:parent;anchors.margins:22
            }
            Atlas {
                id:atlas;visible:Desk.page==="windows";monitor:popupRoot.screen
                anchors.fill:parent;anchors.margins:24
            }
            Dashboard {
                visible:popupRoot.hub;monitor:popupRoot.screen
                anchors.fill:parent;anchors.margins:20
            }
            Studio {
                visible:Desk.page==="settings";monitor:popupRoot.screen
                anchors.fill:parent;anchors.margins:22
            }
            }
        }
    }
}
