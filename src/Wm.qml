pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "Niri.js" as Protocol

Singleton {
    id: wm
    readonly property string socketPath: Quickshell.env("NIRI_SOCKET") || ""
    readonly property bool niri: socketPath.length>0
    readonly property string name: niri?"Niri":"Hyprland"
    property var state: Protocol.empty()
    property string issue:""
    readonly property bool ready:niri?events.connected && state.spaces.length>0:!!hypr.item?.output
    readonly property var spaces:niri?Protocol.workspaceMap(state):(hypr.item?.spaces||[])
    readonly property var windows:niri?Protocol.windowMap(state):(hypr.item?.windows||[])
    readonly property string output:niri?(spaces.find(v=>v.focused)?.output||""):(hypr.item?.output||"")
    readonly property string keyboard:state.layouts[state.layout]||""
    Loader {id:hypr;active:!wm.niri;source:active?"HyprBridge.qml":""}
    Socket {
        id: events
        path:wm.socketPath
        parser:SplitParser {
            onRead:line=>{
                try {
                    const msg=JSON.parse(line)
                    if(msg.Err){wm.issue=String(msg.Err);return}
                    const next=Protocol.reduce(wm.state,msg)
                    if(next!==wm.state)wm.state=next
                }catch(err){console.warn("Niri IPC",err)}
            }
        }
        onConnectedChanged:{
            if(connected){
                wm.issue=""
                write('"EventStream"\n')
                flush()
            }else wm.state=Protocol.empty()
        }
    }
    Socket {
        id:actions
        path:wm.socketPath
        parser:SplitParser {
            onRead:line=>{
                try {wm.issue=String(JSON.parse(line).Err||"")}
                catch(err){console.warn("Niri reply",err)}
            }
        }
    }
    function connectSockets(){
        if(!niri)return
        if(!events.connected)events.connected=true
        if(!actions.connected)actions.connected=true
    }
    Component.onCompleted:connectSockets()
    Timer {
        interval:1800;repeat:true
        running:wm.niri && (!events.connected || !actions.connected)
        onTriggered:wm.connectSockets()
    }
    function perform(kind,id,target){
        if(!niri){if(hypr.item)hypr.item.perform(kind,id,target);return}
        const msg=Protocol.request(kind,id,target)
        if(!actions.connected || !msg){issue="Niri IPC · "+kind;return}
        actions.write(msg)
        actions.flush()
    }
    function local(screen){
        const key=screen?.name||output
        return spaces.filter(v=>v.output===key || !v.output).sort((a,b)=>a.num-b.num)
    }
    function active(screen){
        return local(screen).find(v=>v.active) || null
    }
    function title(screen){
        const d=active(screen)
        const w=windows.find(v=>v.output===screen?.name && v.focused)||
            windows.find(v=>v.id===d?.last)
        return w?.title||""
    }
    function strip(screen,count){
        const ws=local(screen)
        if(niri){
            const at=Math.max(0,ws.findIndex(x=>x.active))
            const first=Math.max(0,Math.min(at-Math.floor(count/2),ws.length-count))
            return ws.slice(first,first+count)
        }
        const current=active(screen)?.num||1
        const start=Math.max(1,current-count+1)
        return Array.from({length:count},(_,i)=>spaces.find(s=>s.num===start+i)||
            {id:start+i,num:start+i,active:false,used:false,name:""})
    }
    function scroll(screen,step){
        const ws=local(screen)
        const current=active(screen)
        if(!current)return
        const dest=niri?ws[ws.findIndex(v=>v.id===current.id)+step]?.id:Math.max(1,current.num+step)
        if(dest!==undefined && dest!==current.id)perform("workspace",dest)
    }
    function group(appId){
        const key=String(appId||"").trim().toLowerCase().replace(/\.desktop$/,"")
        const last=key.split(".").pop()
        if(key==="kyrina-terminal" || last==="kitty")return "kyrina-terminal"
        return last || key
    }
    function cycle(list){
        if(!list || !list.length)return false
        const current=list.findIndex(x=>x.focused)
        const next=list[(current+1)%list.length]
        perform("focus",next.id)
        return true
    }
}
