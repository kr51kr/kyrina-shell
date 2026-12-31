pragma Singleton
import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import "Logic.js" as Logic

Singleton {
    id: root
    Settings {
        id: previousStore
        category: "kyrina/v4"
        property string profiles: ""
        property bool receive: false
        property int current: 0
        property bool english: false
    }
    Settings {
        id: store
        category: "kyrina/v5"
        property string stars:"[]"
        property bool initialized:false
        property string profiles: ""
        property bool receive: false
        property int current: 0
        property bool english: false
    }
    function tr(ru,en){ return english ? en : ru }
    property alias receive:store.receive
    property alias english: store.english
    readonly property var names: ["Pearl", "Orbit", "Focus"]
    readonly property int index: store.current
    property var saved: []
    property var p: Logic.defaults(0)
    readonly property var specs:Logic.indexByKey
    readonly property var factory:Logic.defaults(index)
    property var stars:[]
    property var back:[]
    property var forward:[]
    property string lastKey:""
    property double lastChange:0
    readonly property bool canUndo:back.length>0
    readonly property bool canRedo:forward.length>0
    function favorite(k){
        stars=stars.includes(k)?stars.filter(v=>v!==k):stars.concat([k])
        store.stars=JSON.stringify(stars)
        store.sync()
    }
    function unit(s){return Logic.unitLabel(s,english)}
    function normalized(k,v){return Logic.coerce(k,v,p[k])}
    function record(next,key){
        if(next===p)return
        const nowMs=Date.now()
        if(!key || key!==lastKey || nowMs-lastChange>650 || !back.length)
            back=back.slice(-39).concat([p])
        lastKey=key||""
        lastChange=nowMs
        forward=[]
        p=next
        write.restart()
    }
    function undo(){
        if(!canUndo)return
        forward=forward.concat([p])
        p=back[back.length-1];back=back.slice(0,-1)
        lastKey="";write.restart()
    }
    function redo(){
        if(!canRedo)return
        back=back.concat([p])
        p=forward[forward.length-1];forward=forward.slice(0,-1)
        lastKey="";write.restart()
    }
    function apply(changes){record(Logic.merge(p,changes),"")}
    function resetOne(key){
        const changes={}
        changes[key]=factory[key]
        apply(changes)
    }
    function resetGroup(group){
        const changes={}
        Logic.catalog.forEach(d=>{if(d.g===group)changes[d.k]=factory[d.k]})
        if(group===0){changes.tint=factory.tint;changes.customAccent=""}
        if(group===3)changes.photo=factory.photo
        apply(changes)
    }
    property bool ready: false
    Component.onCompleted: {
        if(!store.initialized){
            if(previousStore.profiles){
                store.profiles=previousStore.profiles
                store.current=previousStore.current
                store.receive=previousStore.receive
                store.english=previousStore.english
            }
            store.initialized=true
            store.sync()
        }
        try {
            const keys=JSON.parse(store.stars)
            if(Array.isArray(keys))stars=keys.filter(k=>typeof k==="string"&&!!Logic.indexByKey[k])
        }catch(e){console.warn("Favorites",e)}
        let data=[]
        try { data=JSON.parse(store.profiles||"[]") } catch(e) { console.warn("Invalid profile",e) }
        if(!Array.isArray(data))data=[]
        saved=[0,1,2].map(i=>Logic.restore(data[i],i))
        if(index<0||index>2)store.current=0
        p=saved[index]
        ready=true
    }
    function save(){
        if(!ready)return
        const all=saved.slice()
        all[index]=p
        saved=all
        store.profiles=JSON.stringify(all)
        store.sync()
    }
    Timer { id: write; interval: 180; onTriggered: root.save() }
    Component.onDestruction: { if(ready && store)save() }
    function set(k,v) {
        const changeSet={}
        changeSet[k]=v
        record(Logic.merge(p,changeSet),specs[k]?.lo!==undefined?k:"")
    }
    function choose(i){
        if(i===index||i<0||i>2)return
        write.stop()
        save()
        store.current=i
        p=saved[i]
        back=[];forward=[];lastKey=""
        save()
    }
    function resetTerminal(){resetGroup(5)}
    function reset(){record(Logic.defaults(index),"")}
    readonly property var inks:["#bca8ff","#ffb497","#76e0d1","#9fc8ff","#ef98c8","#d7e286","#e6e5ed"]
    readonly property var lightInks:["#6445ab","#a74425","#006c61","#275a9d","#9c3769","#526409","#353248"]
    // External wallpaper adapters report the actual image displayed by the compositor.
    // Sources: swww, hyprpaper, swaybg and Waypaper. No image-processing packages.
    property var externalWallpapers: ({})
    readonly property var externalWallpaperData:
        externalWallpapers[Wm.output] || externalWallpapers.default ||
        Object.values(externalWallpapers)[0] || null
    readonly property string externalWallpaper: externalWallpaperData?.url || ""
    readonly property string paletteImage: p.wallpaper===3 ? p.photo :
        p.wallpaper===4 ? externalWallpaper : ""
    readonly property bool useWallpaperPalette: (p.wallpaper===4 || p.autoTint) &&
        (p.wallpaper===3 || p.wallpaper===4) && paletteImage.length>0
    Process {
        id: wallpaperWatcher
        command:["python3","-u",Quickshell.shellPath("wallpaper-watch.py")]
        running:root.p.wallpaper===4
        stdout:SplitParser {
            onRead:line=>{
                try {
                    const payload=JSON.parse(line)
                    if(payload.wallpapers && typeof payload.wallpapers==="object")
                        root.externalWallpapers=payload.wallpapers
                }catch(error){console.warn("Kyrina wallpaper watcher:",error)}
            }
        }
    }
    ColorQuantizer {
        id: quant
        source: root.useWallpaperPalette ? root.paletteImage : ""
        depth: 4
        rescaleSize: 64
    }
    function autoColor() {
        const colors=quant.colors || []
        let chosen=null
        let best=-100
        for(let i=0;i<colors.length;i++){
            const c=colors[i]
            if(!c || c.hslHue<0 || c.hslSaturation<0.14)continue
            const light=c.hslLightness
            const score=c.hslSaturation*1.25-Math.abs(light-0.52)*0.42
            if(score>best){best=score;chosen=c}
        }
        return chosen ? Qt.hsla(chosen.hslHue,Math.max(0.58,Math.min(0.88,chosen.hslSaturation)),
            p.light?0.36:0.69,1) : baseAccent
    }
    readonly property color baseAccent: (p.light?lightInks:inks)[p.autoTint ? ([0,1,2,p.tint,p.tint,3,1][p.wallpaper]??p.tint) : p.tint]
    readonly property color accent: useWallpaperPalette ? autoColor() :
        !p.autoTint && /^#[0-9a-fA-F]{6}$/.test(p.customAccent) ? p.customAccent : baseAccent
    readonly property color fg: p.light ? "#201d2e" : "#f6f4ff"
    readonly property color mute: useWallpaperPalette ? Qt.tint(p.light?"#5e5a70":"#c9c1d2",alphaColor(accent,0.18)) :
        (p.light ? "#5e5a70" : "#c1bed1")
    readonly property color bg: useWallpaperPalette ?
        Qt.tint(p.light?"#faf9fa":"#101014",alphaColor(accent,p.light?0.14:0.22)) :
        Qt.tint(p.light?"#fbfafc":"#100f18",alphaColor(accent,p.panelTint/100))
    readonly property color ink: accent.r*0.299+accent.g*0.587+accent.b*0.114 < 0.56 ? "#ffffff" : "#181526"
    readonly property color card: alphaColor(fg,p.cardFill/100)
    readonly property color subtle: alphaColor(accent,0.15)
    readonly property color line: alphaColor(fg,p.border/100)
    readonly property color glass: alphaColor(bg,p.contrast?1:p.alpha/100)
    readonly property color solid: alphaColor(bg,p.contrast?1:p.layerAlpha/100)
    function alphaColor(c,a){ return Qt.rgba(c.r,c.g,c.b,a) }
    property string page:""
    property var owner:null
    property int tab:8
    property int filterGroup:-1
    property bool filterStars:false
    property string queryText:""
    function catalog(group,onlyStars){filterGroup=group;filterStars=!!onlyStars;queryText="";tab=9}
    function show(name,monitor){
        if(owner===monitor && page===name) { dismiss();return }
        owner=monitor || Quickshell.screens[0]
        page=name
    }
    function dismiss(){page="";save()}
    function activeScreen(){
        return Quickshell.screens.find(s=>s.name===Wm.output)||Quickshell.screens[0]
    }
    SystemClock { id: timer; precision:root.p.clockSeconds||root.p.barSeconds?SystemClock.Seconds:SystemClock.Minutes }
    readonly property date now:timer.date
    readonly property string hhmm:Qt.formatTime(now,p.twelve?"h:mm ap":"HH:mm")
    readonly property string withSeconds:Qt.formatTime(now,p.twelve?"h:mm:ss ap":"HH:mm:ss")
    readonly property string day:Qt.locale(english?"en_US":"ru_RU").toString(now,["dddd, d MMMM","ddd, d MMM","dd.MM.yyyy"][p.dateStyle])
    readonly property var apps: DesktopEntries.applications.values
    readonly property var pins:p.pins.map(id=>apps.find(a=>a.id===id)).filter(a=>!!a)
    function entryFor(appId){
        const key=Wm.group(appId)
        if(!key)return null
        return apps.find(a=>a.id===appId) ||
            apps.find(a=>Wm.group(a.startupWmClass)===key) ||
            apps.find(a=>Wm.group(a.id)===key) || null
    }
    function windowIcon(appId){
        const icon=appId==="kyrina-terminal"?"kitty":(entryFor(appId)?.icon||appId||"application-x-executable")
        return Quickshell.iconPath(icon,"application-x-executable")
    }
    function pin(entry){
        let list=p.pins.slice()
        const i=list.indexOf(entry.id)
        if(i>=0)list.splice(i,1)
        else if(list.length<8)list.push(entry.id)
        set("pins",list)
    }
    function runApp(entry, forceNew) {
        if(!entry)return
        if(!forceNew){
            const ids=[entry.id,entry.startupWmClass].map(v=>Wm.group(v)).filter(v=>!!v)
            const matches=Wm.windows.filter(win=>ids.includes(Wm.group(win.app)))
            if(matches.length){
                dismiss()
                Wm.cycle(matches)
                return
            }
        }
        dismiss()
        if(entry.runInTerminal && entry.command.length)Quickshell.execDetached(Logic.kitty(p,accent.toString(),Array.from(entry.command)))
        else entry.execute()
    }
    function openTerminal(){ Quickshell.execDetached(Logic.kitty(p,accent.toString())) }
    function terminal() {dismiss();openTerminal()}
    readonly property var players:Mpris.players.values
    property string preferred:""
    readonly property var player:players.find(x=>x.identity===preferred) || players.find(x=>x.isPlaying) || players[0] || null
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var mic: Pipewire.defaultAudioSource
    PwObjectTracker { objects:[root.sink,root.mic] }
    readonly property var sound: sink?.audio ?? null
    readonly property var voice:mic?.audio??null
    function volume(v) {
        if(sound){sound.muted=false;sound.volume=Math.min(1,Math.max(0,v))}
    }
    property var sys: ({cpu:0,ram:0,battery:-1,brightness:-1,wifi:-1,bt:-1,uptime:"—"})
    property var photos:[]
    property var graph:[]
    property string error:""
    Process {
        id: monitorProc
        command:["python3","-u",Quickshell.shellPath("system.py")]
        running:true
        stdout: SplitParser {
            onRead: line=>{
                try {
                    const o=JSON.parse(line)
                    if(o.photos!==undefined)root.photos=o.photos
                    else {
                        root.sys=o
                        root.graph=root.graph.slice(-29).concat([o.cpu])
                    }
                }catch(e){console.warn(e)}
            }
        }
    }
    Process {
        id: change
        onExited: (code,status)=>{
            if(code!==0) root.error=root.tr("Команда не выполнена. Проверьте права и устройство.","Action failed. Check permissions and device.")
        }
    }
    function adjust(args) {
        if(change.running)return
        error=""
        change.command=args
        change.running=true
    }
    property bool resting:false
    property int seconds:-1
    property double deadline:0
    property bool running:false
    readonly property int lengthMinutes:resting?p.breakMinutes:p.focusMinutes
    readonly property int remaining:seconds<0?lengthMinutes*60:seconds
    readonly property string countdown:Logic.minutes(Math.floor(remaining/60))+":"+Logic.minutes(remaining%60)
    function toggleTimer(){
        if(running){tick();running=false;return}
        deadline=Date.now()+remaining*1000
        seconds=remaining
        running=true
    }
    function clearTimer(){running=false;seconds=-1}
    function tick(){
        seconds=Math.max(0,Math.ceil((deadline-Date.now())/1000))
        if(seconds===0){
            running=false
            resting=!resting
            seconds=-1
            flash("time",tr("Время вышло","Time is up"),resting?tr("Сделайте перерыв","Take a break"):tr("Можно вернуться к работе","Ready to focus"),-1,4600)
            if(resting && p.autoBreak)toggleTimer()
        }
    }
    Timer {interval:500;repeat:true;running:root.running;onTriggered:root.tick()}
    property var banner:null
    function flash(icon,title,detail,value,ms){
        if((p.quiet || (p.focusQuiet && running && !resting)) && icon==="bell")return
        banner={icon:icon,title:title,detail:detail,value:value,screen:activeScreen()}
        vanish.interval=ms
        vanish.restart()
    }
    Timer {id:vanish;onTriggered:root.banner=null}
    property real previous:-1
    property int previousLight:-1
    readonly property real level:sound?(sound.muted?0:Math.round(sound.volume*100)):-1
    onLevelChanged:{
        if(ready && p.osd && previous>=0 && level>=0 && page!=="hub")
            flash(level?"audio":"quiet",tr("Громкость","Volume"),level+"%",level,p.toastTime)
        previous=level
    }
    onSysChanged:{
        if(ready && p.osd && previousLight>=0 && sys.brightness>=0 && sys.brightness!==previousLight && page!=="hub")
            flash("sun",tr("Яркость","Brightness"),sys.brightness+"%",sys.brightness,p.toastTime)
        previousLight=sys.brightness
    }
    Loader {id:inbox;active:root.receive;source:active?"Inbox.qml":""}
    readonly property var notices:inbox.item?.items||[]
    IpcHandler {
        target:"kyrina"
        function timer():void {root.toggleTimer()}
        function quiet():void {root.set("quiet",!root.p.quiet)}
        function windows():void {root.show("windows",root.activeScreen())}
        function overview():void {if(Wm.niri){root.dismiss();Wm.perform("overview")}else root.show("windows",root.activeScreen())}
        function fish():void {
            root.tab=10
            root.owner=root.activeScreen()
            root.page="settings"
        }
        function launcher():void {root.show("apps",root.activeScreen())}
        function dashboard():void {root.show("hub",root.activeScreen())}
        function software():void {root.tab=11;root.owner=root.activeScreen();root.page="settings"}
        function quick():void {root.tab=8;root.owner=root.activeScreen();root.page="settings"}
        function fine():void {root.catalog(-1,false);root.owner=root.activeScreen();root.page="settings"}
        function settings():void {root.show("settings",root.activeScreen())}
        function terminal():void {root.terminal()}
        function close():void {root.dismiss()}
        function profile(number:int):void {root.choose(number-1)}
    }
}
