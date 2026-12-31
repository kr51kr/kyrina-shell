import QtQuick
import Quickshell.Hyprland

Item {
    id: bridge
    readonly property bool lua: Boolean(Hyprland.usingLua ?? false)
    readonly property string output:Hyprland.focusedMonitor?.name||""
    readonly property var windows:Hyprland.toplevels.values.map(w=>({
        id:String(w.address||""),
        title:w.title||"—",
        // Hyprland class is the most reliable identifier for XWayland and native windows.
        app:w.lastIpcObject?.["class"]||w.wayland?.appId||"",
        output:w.monitor?.name||"",
        workspace:w.workspace?.id??0,
        num:w.workspace?.id??0,
        focused:Boolean(w.activated ?? false),
        urgent:Boolean(w.urgent ?? false),
        floating:Boolean(w.lastIpcObject?.floating ?? false)
    })).filter(w=>w.id.length>0)
    readonly property var spaces:Hyprland.workspaces.values.filter(w=>w.id>0).map(w=>({
        id:w.id,num:w.id,name:String(w.id)===w.name?"":w.name,
        output:w.monitor?.name||"",
        active:Boolean(w.monitor?.activeWorkspace?.id===w.id),
        focused:Boolean(Hyprland.focusedWorkspace?.id===w.id),
        urgent:windows.some(x=>x.workspace===w.id&&x.urgent),
        used:windows.some(x=>x.workspace===w.id)
    }))
    property string queuedFocus:""
    Timer {
        id:delayedFocus
        interval:125
        repeat:false
        onTriggered:{
            if(bridge.queuedFocus!==""){
                bridge.sendFocus(bridge.queuedFocus)
                bridge.queuedFocus=""
            }
        }
    }
    function sendWorkspace(workspace){
        if(lua)Hyprland.dispatch("hl.dsp.focus({ workspace = "+JSON.stringify(String(workspace))+" })")
        else Hyprland.dispatch("workspace "+workspace)
    }
    function sendFocus(address){
        if(lua)Hyprland.dispatch("hl.dsp.focus({ window = "+JSON.stringify(address)+" })")
        else Hyprland.dispatch("focuswindow "+address)
    }
    function perform(kind,id,target){
        if(kind==="workspace" && Number.isInteger(id) && id>0){
            sendWorkspace(id)
            return
        }
        const raw=String(id||"")
        if(!/^(0x)?[0-9a-f]+$/i.test(raw))return
        const address="address:0x"+raw.replace(/^0x/i,"")
        if(kind==="focus"){
            const win=windows.find(w=>w.id.toLowerCase().replace(/^0x/,"")===raw.toLowerCase().replace(/^0x/,""))
            if(win && Number.isInteger(win.workspace) && win.workspace>0 &&
                    win.workspace!==Hyprland.focusedWorkspace?.id){
                sendWorkspace(win.workspace)
                queuedFocus=address
                delayedFocus.restart()
            }else sendFocus(address)
        }else if(kind==="move" && Number.isInteger(target) && target>0){
            if(lua)Hyprland.dispatch("hl.dsp.window.move({ workspace = "+JSON.stringify(String(target))+
                ", follow = false, window = "+JSON.stringify(address)+" })")
            else Hyprland.dispatch("movetoworkspacesilent "+target+","+address)
        }
    }
}
