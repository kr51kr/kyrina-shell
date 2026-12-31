#!/usr/bin/env fish
# Kyrina Shell 0.5.2 / GPL-3.0-only
# fish kyrina-0.5.2.fish --try | --check | --install | --extract
# This installer does not download or automatically install packages.
set -l with_deps false
set -l mode --try
if set -q argv[1]
    set mode "$argv[1]"
end
if test "$mode" = --all
    set with_deps true
    set mode --install
end
set -l target ""
set -l base /tmp
if set -q TMPDIR; and test -n "$TMPDIR"
    set base "$TMPDIR"
end
switch "$mode"
    case --help -h
        echo 'Kyrina 0.5.2 · fish kyrina-0.5.2.fish [--all | --try | --install | --extract | --check]'
        echo 'Install dependencies on an up-to-date Arch system'
        echo 'sudo pacman -S --needed quickshell qt6-svg qt6-shadertools python kitty fish ttf-inter papirus-icon-theme fastfetch'
        exit 0
    case --extract
        set base "$PWD"
        set target "$base/kyrina-0.5.2"
    case --install
        set base "$HOME/.config/quickshell"
        if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
            set base "$XDG_CONFIG_HOME/quickshell"
        end
        set target "$base/kyrina-052"
    case --try --check
        # Temporary staging only.
        true
    case '*'
        echo 'Use --try, --check, --install or --extract.' >&2
        exit 2
end
if test "$mode" = --install; or test "$mode" = --try
    if test (id -u) -eq 0
        echo 'Run as a regular user, without sudo.' >&2
        exit 1
    end
    if test "$with_deps" = true
        if not type -q pacman; or not type -q sudo
            echo 'Kyrina --all requires Arch Linux, pacman and sudo.' >&2
            exit 1
        end
        echo 'Kyrina 0.5.2 · Installing core packages (confirmation required).'
        # Use the tty for confirmation even when this program is streamed by curl.
        # Install only core runtime packages by default. Optional software is selected later.
        set -l core quickshell qt6-svg qt6-shadertools python kitty fish ttf-inter papirus-icon-theme fastfetch curl
        echo "Core dependencies:" (string join ', ' $core)
        sudo pacman -S --needed $core < /dev/tty
        or exit 1
        echo "Optional integrations: networkmanager bluez bluez-utils brightnessctl pipewire wireplumber pipewire-pulse playerctl pavucontrol libnotify"
        read -l -P "Install optional desktop integrations? [y/N] " optional < /dev/tty
        if contains -- "$optional" y Y yes YES
            sudo pacman -S --needed networkmanager bluez bluez-utils brightnessctl pipewire wireplumber pipewire-pulse playerctl pavucontrol libnotify < /dev/tty
            or exit 1
        end
        # Hardware-dependent NVIDIA/Intel/AMD drivers remain selectable in Kyrina Software.
    end
    for exe in qs python3 fish kitty
        if not type -q "$exe"
            echo "Missing $exe. See fish kyrina-0.5.fish --help" >&2
            exit 1
        end
    end
end
if test "$mode" = --try
    set -l session "$NIRI_SOCKET$HYPRLAND_INSTANCE_SIGNATURE"
    if test -z "$WAYLAND_DISPLAY"; or test -z "$session"
        echo 'Запустите из терминала в Niri или Hyprland. Open a terminal inside Niri or Hyprland.' >&2
        exit 1
    end
end
if test -n "$target"
    if test -e "$target"; or test -L "$target"
        echo "Already exists, no changes: $target" >&2
        exit 1
    end
end
umask 077
mkdir -p -- "$base"; or exit 1
set -g kyrina_stage (mktemp -d -- "$base/.kyrina-05.XXXXXXXX")
or exit 1
if test -z "$kyrina_stage"; or not test -d "$kyrina_stage"
    exit 1
end
function __kyrina_clean --on-event fish_exit
    if set -q kyrina_stage; and test -n "$kyrina_stage"; and test -d "$kyrina_stage"; and not test -L "$kyrina_stage"
        for item in Logic.js Icons.js Desk.qml system.py Txt.qml Glyph.qml Surface.qml Btn.qml Range.qml Choose.qml Flip.qml Section.qml Hint.qml Scene.js Backdrop.qml Player.qml Metrics.qml Desktop.qml Bar.qml Dock.qml Launcher.qml CalendarBox.qml Dashboard.qml Studio.qml TerminalPreview.qml Overlay.qml shell.qml README.md LICENSE Niri.js Wm.qml HyprBridge.qml Atlas.qml lens.frag Build.js GlassSettings.qml Inbox.qml Toast.qml SessionSettings.qml tests.cjs FishSetup.qml TuningControl.qml AllSettings.qml QuickSetup.qml Packages.js inventory.py Software.qml bake.fish check.fish lens.frag.qsb kyrina-logo.ansi kyrina-glass.jsonc kyrina-ascii.jsonc kyrina-fetch.fish kyrina-auto.fish kyrina-primary.fish kyrina-fastfetch.png wallpaper-watch.py
            rm -f -- "$kyrina_stage/$item"
        end
        rmdir -- "$kyrina_stage" 2>/dev/null
    end
end
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
function defaults(index) {
    const shared = {
        "fishKeys":0,"fishSymbol":0,"fishDepth":1,"fishGitDirty":true,"fishGitNew":false,"fishWrap":false,"fishPrivate":false,"fishColor":0,"fishSuggestColor":0,
        size:48, gap:12, radius:26, alpha:60, border:19, tint:0, customAccent:"", autoTint:false, light:false,
        position:0, count:6, dots:true, clock:true, twelve:false, tray:true, music:true,
        power:true, stats:true, windowTitle:false, dock:true, dockEdge:0, dockSize:42, dockSpace:12,
        zoom:24, autoHide:false, names:true, motion:210, reserve:true,
        wallpaper:0, photo:"", shade:8, widget:true, widgetPlace:0, clockSize:92,
        track:true, resources:false, clockOpacity:96, font:14, termClear:17, padding:14,
        termColor:0, cursor:1, hints:true, fontFamily:0, scrollback:10000,
        blur:true,liquid:true,shine:66,bend:54,follow:true,dim:28,layerAlpha:79,contrast:false,
        showWindows:true,layout:true,runningApps:true,localDock:false,runningLimit:6,clickSwitch:true,
        termBlur:true,termCols:102,termRows:30,termLine:2,trail:true,blink:true,tabs:1,
        promptStyle:1,greeting:false,clockPrompt:false,termBell:false,ligatures:true,termAccent:true,
        focusMinutes:25,breakMinutes:5,showTimer:true,quiet:false,notifyTime:6,osd:true,
        pins:[], order:["clock","song","status","battery","tray"]
    }
    const changes = [
        {position:1,dockEdge:0,windowTitle:true,wallpaper:5,widgetPlace:1,
         dockSize:50,zoom:32,clockSize:115,termClear:27},
        {position:0,size:52,gap:10,radius:24,alpha:67,tint:1,wallpaper:1,widgetPlace:0,
         dockSize:51,zoom:34,dots:false,stats:false,termColor:1,windowTitle:true},
        {position:2,alpha:98,liquid:false,blur:false,tint:2,wallpaper:2,size:42,gap:5,radius:11,count:4,
         zoom:0,dockSize:35,dockEdge:1,autoHide:true,track:false,resources:true,
         widgetPlace:2,clockSize:70,motion:120,termColor:2,termClear:0}
    ]
    return Object.assign(shared,{"uiScale":100,
        "settingsWidth":990,
        "settingsHeight":770,
        "compactNav":false,
        "rowGap":12,
        "btnCurve":13,
        "tipDelay":400,
        "searchHeight":57,
        "searchIcon":34,
        "searchDetail":true,
        "searchWidth":670,
        "hubWidth":410,
        "hubSide":0,
        "stripGap":4,
        "dotSmall":8,
        "dotWide":21,
        "dotIdle":30,
        "titleFont":14,
        "barClockFont":15,
        "barSeconds":false,
        "reverseScroll":false,
        "traySize":18,
        "batteryWarn":18,
        "volumeStep":4,
        "dockInset":9,
        "dockHideMs":450,
        "dockHot":5,
        "dockRound":27,
        "zoomSpread":30,
        "markers":true,
        "markerLength":15,
        "markerWidth":4,
        "photoFill":0,
        "wallTint":0,
        "clockSeconds":false,
        "clockWeight":1,
        "tracking":-3,
        "dateVisible":true,
        "dateStyle":0,
        "dateFont":14,
        "dateSpace":2.4,
        "dateCaps":true,
        "widgetY":41,
        "widgetX":11,
        "widgetWidth":410,
        "widgetGap":12,
        "splitPad":false,
        "padTop":14,
        "padRight":14,
        "padBottom":14,
        "padLeft":14,
        "beamSize":1.5,
        "underlineSize":2,
        "blinkSpeed":0.55,
        "blinkStop":15,
        "trailDelay":2,
        "mouseWait":3,
        "scrollSpeed":5,
        "inactiveText":100,
        "tabsSide":0,
        "tabsMin":2,
        "tabsGap":0,
        "frameInset":2,
        "frameLight":9,
        "shineSpan":160,
        "dispersion":10,
        "lensWidth":78,
        "glowRange":145,
        "panelTint":6.5,
        "cardFill":7,
        "toastTime":1450,
        "toastWidth":355,
        "focusQuiet":false,
        "autoBreak":false},changes[index]||{})
}
function restore(raw,index) {
    const out=defaults(index)
    if (!raw) return out
    for(const k of Object.keys(out)){
        if(typeof out[k]===typeof raw[k] && !Array.isArray(out[k])) out[k]=coerce(k,raw[k],out[k])
    }
    if(!Number.isInteger(out.tint)||out.tint<0||out.tint>6)out.tint=0
    if(!/^#[0-9a-fA-F]{6}$/.test(out.customAccent))out.customAccent=""
    if(out.photo && !out.photo.startsWith("file:///"))out.photo=""
    if(Array.isArray(raw.pins)) out.pins=raw.pins.filter((v,i,a)=>typeof v==="string" && a.indexOf(v)===i).slice(0,8)
    if(Array.isArray(raw.order) && raw.order.length===out.order.length && out.order.every(v=>raw.order.indexOf(v)>=0)) out.order=raw.order.slice()
    return out
}
function changeOrder(a,from,to) {
    const b=a.slice()
    if(to>=0 && to<b.length && from>=0 && from<b.length)b.splice(to,0,b.splice(from,1)[0])
    return b
}
function score(entry,q) {
    const name=entry.name.toLowerCase(), id=entry.id.toLowerCase()
    if(!q)return 1
    if(name===q)return 1000
    if(name.startsWith(q))return 850
    if(name.includes(q)||id.includes(q))return 600
    if((entry.genericName||"").toLowerCase().includes(q))return 350
    let last=-1, loss=0
    for(const ch of q){
        const at=name.indexOf(ch,last+1)
        if(at<0)return -1
        loss+=at-last-1
        last=at
    }
    return 250-Math.min(249,loss)
}
function matches(apps,query,pins) {
    const q=query.trim().toLowerCase()
    return apps.map(a=>({app:a,n:score(a,q)})).filter(a=>a.n>=0).sort((a,b)=>{
        const f=Number(pins.includes(b.app.id))-Number(pins.includes(a.app.id))
        return b.n-a.n || f || a.app.name.localeCompare(b.app.name)
    }).map(pair=>pair.app)
}
function terminalTheme(p,accent){
    const theme=[
        ["#101224","#f1edff","#c6b4ff"],["#241520","#fff2ea","#ffb597"],
        ["#091e26","#edffff","#6bdac5"],["#f8f3eb","#242433","#884b80"],
        ["#08090b","#e6e7eb","#d2e6fb"]
    ][p.termColor].slice()
    if(p.termAccent && /^#[0-9a-f]{6}$/i.test(accent||"")){
        const channels=[1,3,5].map(i=>parseInt(accent.slice(i,i+2),16))
        const sum=channels[0]*.3+channels[1]*.59+channels[2]*.11
        const delta=p.termColor===3?Math.min(0,106-sum):Math.max(0,176-sum)
        theme[2]="#"+channels.map(c=>Math.max(0,Math.min(255,Math.round(c+delta))).toString(16).padStart(2,"0")).join("")
    }
    return theme
}
function fishSymbol(p){return ["❯","›","→","λ","»"][p.fishSymbol]}
function fishInit(p){
    const list=["set -g fish_autosuggestion_enabled "+(p.hints?"1":"0")]
    if(!p.greeting)list.push("function fish_greeting; end")
    if(p.fishKeys){
        const keymap=["","fish_default_key_bindings","fish_vi_key_bindings","fish_hybrid_key_bindings"][p.fishKeys]
        list.push("set -g fish_key_bindings "+keymap)
    }
    if(p.fishSuggestColor)list.push("set -g fish_color_autosuggestion "+["","brblack","brblue","cyan"][p.fishSuggestColor])
    if(p.promptStyle){
        const ink=["cyan","green","yellow","magenta","normal"][p.fishColor]
        const head=p.promptStyle===2?\'printf "%s@%s " (whoami) (prompt_hostname); \':""
        const git=p.promptStyle===3?"fish_git_prompt; ":""
        if(git){
            list.push("set -g __fish_git_prompt_showdirtystate "+(p.fishGitDirty?"1":"0"))
            list.push("set -g __fish_git_prompt_showuntrackedfiles "+(p.fishGitNew?"1":"0"))
        }
        list.push("function fish_prompt; set_color "+ink+"; "+head+
            "prompt_pwd --dir-length="+coerce("fishDepth",p.fishDepth,1)+"; "+git+
            (p.fishWrap?"echo; ":"")+\'set_color normal; printf " \'+fishSymbol(p)+\' "; end\')
    }
    if(p.clockPrompt)list.push(\'function fish_right_prompt; set_color brblack; date "+%H:%M"; set_color normal; end\')
    return list.join("; ")
}
function kitty(p,accent,program) {
    const init=fishInit(p)
    const start=p.fishPrivate?["fish","--private"]:["fish"]
    const theme=terminalTheme(p,accent)
    const options={
        font_family:["monospace","JetBrains Mono","Fira Code","Iosevka"][p.fontFamily],
        font_size:p.font,window_padding_width:p.splitPad?[p.padTop,p.padRight,p.padBottom,p.padLeft].join(" "):p.padding,
        background_opacity:((100-p.termClear)/100).toFixed(2),scrollback_lines:p.scrollback,
        background:theme[0],foreground:theme[1],cursor:theme[2],color6:theme[2],color14:theme[2],
        selection_background:theme[2],selection_foreground:theme[0],cursor_text_color:theme[0],
        background_blur:p.termBlur&&p.termClear>0?1:0,remember_window_size:"no",
        initial_window_width:p.termCols+"c",initial_window_height:p.termRows+"c",
        cursor_blink_interval:p.blink?p.blinkSpeed:0,cursor_trail:p.trail?p.trailDelay:0,
        cursor_beam_thickness:p.beamSize,cursor_underline_thickness:p.underlineSize,
        cursor_stop_blinking_after:p.blinkStop,mouse_hide_wait:p.mouseWait,
        wheel_scroll_multiplier:p.scrollSpeed,inactive_text_alpha:(p.inactiveText/100).toFixed(2),
        tab_bar_min_tabs:p.tabsMin,tab_bar_margin_width:p.tabsGap,
        tab_bar_style:["fade","powerline","separator","hidden"][p.tabs],
        tab_bar_edge:p.tabsSide?"bottom":"top",active_tab_background:theme[2],active_tab_foreground:theme[0],
        enable_audio_bell:p.termBell?"yes":"no",disable_ligatures:p.ligatures?"never":"always",
        shell_integration:"no-cursor",cursor_shape:["block","beam","underline"][p.cursor],
        shell:start.join(" ")+" -C \'"+init+"\'"
    }
    if(p.termLine>0)options.modify_font="cell_height "+p.termLine+"px"
    const args=["kitty","--config","NONE","--class","kyrina-terminal"]
    Object.keys(options).forEach(k=>args.push("-o",k+"="+options[k]))
    return args.concat(program || start.concat(["-C",init]))
}
function minutes(n) { return String(n).padStart(2,"0") }
function calendar(year,month) {
    const offset=(new Date(year,month,1).getDay()+6)%7
    const last=new Date(year,month+1,0).getDate()
    return Array.from({length:42},(_,i)=>i>=offset && i<last+offset?i+1-offset:0)
}

// Search, bounds and step sizes are shared between the compact and detailed controls.
var catalog=[
    {"k":"autoTint","g":0,"ru":"Акцент из обоев","en":"Accent from wallpaper"},
    {"k":"light","g":0,"ru":"Светлая тема","en":"Light theme"},
    {"k":"border","g":0,"ru":"Контраст рамок","en":"Outline intensity","lo":0,"hi":60,"step":1,"unit":"%"},
    {"k":"motion","g":0,"ru":"Длительность анимаций","en":"Motion duration","lo":0,"hi":500,"step":1,"unit":"ms"},
    {"k":"uiScale","g":0,"ru":"Масштаб окон Kyrina","en":"Kyrina window scale","lo":80,"hi":145,"step":1,"unit":"%"},
    {"k":"settingsWidth","g":0,"ru":"Ширина настроек","en":"Settings width","lo":720,"hi":1500,"step":10,"unit":"px"},
    {"k":"settingsHeight","g":0,"ru":"Высота настроек","en":"Settings height","lo":540,"hi":1150,"step":10,"unit":"px"},
    {"k":"compactNav","g":0,"ru":"Только значки в боковом меню","en":"Icon-only sidebar"},
    {"k":"rowGap","g":0,"ru":"Интервал строк настроек","en":"Settings row spacing","lo":5,"hi":24,"step":1,"unit":"px"},
    {"k":"btnCurve","g":0,"ru":"Скругление кнопок","en":"Button corners","lo":0,"hi":22,"step":1,"unit":"px"},
    {"k":"tipDelay","g":0,"ru":"Задержка подсказок","en":"Tooltip delay","lo":0,"hi":1500,"step":25,"unit":"ms"},
    {"k":"searchHeight","g":0,"ru":"Высота строк поиска","en":"Search result height","lo":48,"hi":84,"step":1,"unit":"px"},
    {"k":"searchIcon","g":0,"ru":"Размер значков поиска","en":"Search icon size","lo":20,"hi":46,"step":1,"unit":"px"},
    {"k":"searchDetail","g":0,"ru":"Подписи в поиске","en":"App descriptions in search"},
    {"k":"searchWidth","g":0,"ru":"Ширина поиска","en":"Launcher width","lo":520,"hi":1000,"step":10,"unit":"px"},
    {"k":"hubWidth","g":0,"ru":"Ширина центра управления","en":"Controls width","lo":384,"hi":640,"step":2,"unit":"px"},
    {"k":"hubSide","g":0,"ru":"Сторона центра управления","en":"Control center side","r":["Авто","Слева","Справа"],"e":["Auto","Left","Right"]},
    {"k":"position","g":1,"ru":"Расположение","en":"Position","r":["Слева","Сверху","Справа"],"e":["Left","Top","Right"]},
    {"k":"size","g":1,"ru":"Толщина панели","en":"Thickness","lo":42,"hi":86,"step":1,"unit":"px"},
    {"k":"gap","g":1,"ru":"Отступ от экрана","en":"Screen inset","lo":0,"hi":26,"step":1,"unit":"px"},
    {"k":"count","g":1,"ru":"Рабочие столы","en":"Workspaces","lo":1,"hi":12,"step":1,"unit":""},
    {"k":"dots","g":1,"ru":"Точки вместо номеров","en":"Workspace dots"},
    {"k":"showWindows","g":1,"ru":"Кнопка обзора окон","en":"Window overview button"},
    {"k":"layout","g":1,"ru":"Переключатель раскладки Niri","en":"Niri keyboard switcher"},
    {"k":"windowTitle","g":1,"ru":"Заголовок окна","en":"Window title"},
    {"k":"clock","g":1,"ru":"Часы на панели","en":"Panel clock"},
    {"k":"tray","g":1,"ru":"Системный трей","en":"System tray"},
    {"k":"music","g":1,"ru":"Музыка на панели","en":"Panel media controls"},
    {"k":"power","g":1,"ru":"Батарея на панели","en":"Panel battery"},
    {"k":"stats","g":1,"ru":"Звук на панели","en":"Panel audio"},
    {"k":"stripGap","g":1,"ru":"Интервал между модулями","en":"Module spacing","lo":0,"hi":12,"step":1,"unit":"px"},
    {"k":"dotSmall","g":1,"ru":"Диаметр точки","en":"Workspace dot","lo":3,"hi":14,"step":1,"unit":"px"},
    {"k":"dotWide","g":1,"ru":"Длина активной точки","en":"Active dot length","lo":14,"hi":38,"step":1,"unit":"px"},
    {"k":"dotIdle","g":1,"ru":"Яркость свободного стола","en":"Empty workspace opacity","lo":5,"hi":95,"step":1,"unit":"%"},
    {"k":"titleFont","g":1,"ru":"Размер заголовка окна","en":"Window title font","lo":10,"hi":20,"step":1,"unit":"px"},
    {"k":"barClockFont","g":1,"ru":"Размер часов на панели","en":"Panel clock font","lo":11,"hi":20,"step":1,"unit":"px"},
    {"k":"barSeconds","g":1,"ru":"Секунды на панели","en":"Panel clock seconds"},
    {"k":"reverseScroll","g":1,"ru":"Обратить прокрутку рабочих столов","en":"Reverse workspace scroll"},
    {"k":"traySize","g":1,"ru":"Размер значков трея","en":"Tray icon size","lo":12,"hi":28,"step":1,"unit":"px"},
    {"k":"batteryWarn","g":1,"ru":"Порог низкого заряда","en":"Low battery threshold","lo":5,"hi":50,"step":1,"unit":"%"},
    {"k":"volumeStep","g":1,"ru":"Шаг громкости колёсиком","en":"Volume wheel step","lo":1,"hi":15,"step":1,"unit":"%"},
    {"k":"dock","g":2,"ru":"Показывать док","en":"Show dock"},
    {"k":"dockEdge","g":2,"ru":"Сторона дока","en":"Dock side","r":["Снизу","Сбоку"],"e":["Bottom","Side"]},
    {"k":"autoHide","g":2,"ru":"Скрывать до наведения на край","en":"Reveal at screen edge"},
    {"k":"reserve","g":2,"ru":"Оставлять место под док","en":"Reserve space for the dock"},
    {"k":"names","g":2,"ru":"Подписи при наведении","en":"Show tooltips"},
    {"k":"dockSize","g":2,"ru":"Размер значков","en":"Icon size","lo":22,"hi":92,"step":1,"unit":"px"},
    {"k":"dockSpace","g":2,"ru":"Расстояние между значками","en":"Icon spacing","lo":4,"hi":28,"step":1,"unit":"px"},
    {"k":"zoom","g":2,"ru":"Увеличение при наведении","en":"Hover zoom","lo":0,"hi":60,"step":1,"unit":"%"},
    {"k":"runningApps","g":2,"ru":"Показывать незакреплённые приложения","en":"Show unpinned apps"},
    {"k":"localDock","g":2,"ru":"Только окна этого монитора","en":"Only windows on this display"},
    {"k":"clickSwitch","g":2,"ru":"Щелчок переключает окна приложения","en":"Click to cycle app windows"},
    {"k":"runningLimit","g":2,"ru":"Максимум новых значков","en":"Maximum extra icons","lo":1,"hi":10,"step":1,"unit":""},
    {"k":"dockInset","g":2,"ru":"Отступ дока от края","en":"Dock edge inset","lo":0,"hi":36,"step":1,"unit":"px"},
    {"k":"dockHideMs","g":2,"ru":"Задержка скрытия","en":"Hide delay","lo":0,"hi":2500,"step":25,"unit":"ms"},
    {"k":"dockHot","g":2,"ru":"Полоса для вызова дока","en":"Reveal strip","lo":1,"hi":16,"step":1,"unit":"px"},
    {"k":"dockRound","g":2,"ru":"Скругление встроенных значков","en":"Built-in icon corners","lo":0,"hi":50,"step":1,"unit":"%"},
    {"k":"zoomSpread","g":2,"ru":"Увеличение соседних значков","en":"Neighbor zoom influence","lo":0,"hi":80,"step":1,"unit":"%"},
    {"k":"markers","g":2,"ru":"Индикаторы открытых программ","en":"Running indicators"},
    {"k":"markerLength","g":2,"ru":"Длина индикатора активности","en":"Active indicator length","lo":4,"hi":20,"step":1,"unit":"px"},
    {"k":"markerWidth","g":2,"ru":"Толщина индикатора","en":"Indicator thickness","lo":2,"hi":6,"step":1,"unit":"px"},
    {"k":"shade","g":3,"ru":"Затемнение","en":"Dimming","lo":0,"hi":75,"step":1,"unit":"%"},
    {"k":"wallpaper","g":3,"ru":"Выбор обоев","en":"Wallpaper","r":["Vesper","Sakura","Fjord","Фото","Системные","Nacre","Coral"],"e":["Vesper","Sakura","Fjord","Photo","External","Nacre","Coral"]},
    {"k":"photoFill","g":3,"ru":"Масштаб фотографии","en":"Photo fit","r":["Заполнить","Вписать","Растянуть"],"e":["Cover","Fit","Stretch"]},
    {"k":"wallTint","g":3,"ru":"Тонировка обоев акцентом","en":"Wallpaper accent wash","lo":0,"hi":55,"step":1,"unit":"%"},
    {"k":"widget","g":4,"ru":"Часы на рабочем столе","en":"Desktop clock"},
    {"k":"twelve","g":4,"ru":"12-часовой формат","en":"12-hour clock"},
    {"k":"track","g":4,"ru":"Обложка и управление музыкой","en":"Media controls"},
    {"k":"resources","g":4,"ru":"График процессора и память","en":"CPU graph and memory"},
    {"k":"widgetPlace","g":4,"ru":"Положение виджетов","en":"Widget placement","r":["Слева","По центру","Справа"],"e":["Left","Center","Right"]},
    {"k":"clockSize","g":4,"ru":"Размер часов","en":"Clock size","lo":32,"hi":200,"step":1,"unit":"px"},
    {"k":"clockOpacity","g":4,"ru":"Непрозрачность часов","en":"Clock opacity","lo":30,"hi":100,"step":1,"unit":"%"},
    {"k":"clockSeconds","g":4,"ru":"Секунды на рабочем столе","en":"Desktop seconds"},
    {"k":"clockWeight","g":4,"ru":"Насыщенность цифр","en":"Clock weight","r":["Тонкие","Лёгкие","Обычные","Жирные"],"e":["Thin","Light","Regular","Bold"]},
    {"k":"tracking","g":4,"ru":"Расстояние между цифрами","en":"Clock letter spacing","lo":-6,"hi":12,"step":0.5,"unit":"px"},
    {"k":"dateVisible","g":4,"ru":"Дата под часами","en":"Date below clock"},
    {"k":"dateStyle","g":4,"ru":"Формат даты","en":"Date format","r":["Полная","Короткая","Цифрами"],"e":["Full","Short","Numeric"]},
    {"k":"dateFont","g":4,"ru":"Размер даты","en":"Date font","lo":10,"hi":26,"step":1,"unit":"px"},
    {"k":"dateSpace","g":4,"ru":"Интервал букв даты","en":"Date letter spacing","lo":0,"hi":6,"step":0.2,"unit":"px"},
    {"k":"dateCaps","g":4,"ru":"Дата заглавными","en":"Uppercase date"},
    {"k":"widgetY","g":4,"ru":"Положение виджетов по вертикали","en":"Widget vertical position","lo":0,"hi":100,"step":1,"unit":"%"},
    {"k":"widgetX","g":4,"ru":"Отступ виджетов сбоку","en":"Widget side margin","lo":0,"hi":35,"step":1,"unit":"%"},
    {"k":"widgetWidth","g":4,"ru":"Ширина группы виджетов","en":"Widget group width","lo":320,"hi":620,"step":2,"unit":"px"},
    {"k":"widgetGap","g":4,"ru":"Зазор между виджетами","en":"Widget spacing","lo":0,"hi":36,"step":1,"unit":"px"},
    {"k":"termColor","g":5,"ru":"Палитра терминала","en":"Terminal palette","r":["Iris","Ember","Lagoon","Paper","Carbon"],"e":["Iris","Ember","Lagoon","Paper","Carbon"]},
    {"k":"termAccent","g":5,"ru":"Цвет курсора из темы оболочки","en":"Use shell accent for cursor"},
    {"k":"termBlur","g":5,"ru":"Размытие фона Kitty при прозрачности","en":"Blur behind transparent Kitty windows"},
    {"k":"fontFamily","g":5,"ru":"Шрифт","en":"Font","r":["Mono","JetBrains Mono","Fira Code","Iosevka"],"e":["Mono","JetBrains Mono","Fira Code","Iosevka"]},
    {"k":"font","g":5,"ru":"Размер текста","en":"Text size","lo":7,"hi":42,"step":0.5,"unit":"pt"},
    {"k":"termClear","g":5,"ru":"Прозрачность","en":"Transparency","lo":0,"hi":65,"step":1,"unit":"%"},
    {"k":"padding","g":5,"ru":"Отступы","en":"Padding","lo":0,"hi":30,"step":0.5,"unit":"pt"},
    {"k":"termLine","g":5,"ru":"Дополнительный интервал строк","en":"Extra line spacing","lo":0,"hi":12,"step":1,"unit":"px"},
    {"k":"ligatures","g":5,"ru":"Лигатуры шрифта","en":"Font ligatures"},
    {"k":"termCols","g":5,"ru":"Столбцы","en":"Columns","lo":60,"hi":200,"step":1,"unit":""},
    {"k":"termRows","g":5,"ru":"Строки","en":"Rows","lo":16,"hi":70,"step":1,"unit":""},
    {"k":"scrollback","g":5,"ru":"История вывода","en":"Scrollback lines","lo":1000,"hi":50000,"step":1000,"unit":""},
    {"k":"cursor","g":5,"ru":"Курсор","en":"Cursor","r":["Блок","Черта","Линия"],"e":["Block","Beam","Underline"]},
    {"k":"blink","g":5,"ru":"Мигающий курсор","en":"Blinking cursor"},
    {"k":"trail","g":5,"ru":"Анимированный след курсора","en":"Cursor trail"},
    {"k":"termBell","g":5,"ru":"Звуковой сигнал","en":"Audio bell"},
    {"k":"tabs","g":5,"ru":"Вкладки","en":"Tabs","r":["Fade","Powerline","Line","Скрыть"],"e":["Fade","Powerline","Line","Hidden"]},
    {"k":"splitPad","g":5,"ru":"Раздельные отступы терминала","en":"Independent padding"},
    {"k":"padTop","g":5,"ru":"Сверху","en":"Top padding","lo":0,"hi":48,"step":0.5,"unit":"pt"},
    {"k":"padRight","g":5,"ru":"Справа","en":"Right padding","lo":0,"hi":48,"step":0.5,"unit":"pt"},
    {"k":"padBottom","g":5,"ru":"Снизу","en":"Bottom padding","lo":0,"hi":48,"step":0.5,"unit":"pt"},
    {"k":"padLeft","g":5,"ru":"Слева","en":"Left padding","lo":0,"hi":48,"step":0.5,"unit":"pt"},
    {"k":"beamSize","g":5,"ru":"Толщина курсора-черты","en":"Beam thickness","lo":0.5,"hi":6,"step":0.1,"unit":"pt"},
    {"k":"underlineSize","g":5,"ru":"Толщина подчёркивания курсора","en":"Underline thickness","lo":0.5,"hi":6,"step":0.1,"unit":"pt"},
    {"k":"blinkSpeed","g":5,"ru":"Интервал мигания","en":"Blink interval","lo":0.15,"hi":1.5,"step":0.05,"unit":"s"},
    {"k":"blinkStop","g":5,"ru":"Остановка мигания после паузы","en":"Stop blinking after idle","lo":0,"hi":90,"step":1,"unit":"s"},
    {"k":"trailDelay","g":5,"ru":"Задержка следа курсора","en":"Cursor trail delay","lo":1,"hi":30,"step":1,"unit":"ms"},
    {"k":"mouseWait","g":5,"ru":"Скрытие указателя в Kitty","en":"Mouse hide delay","lo":0,"hi":15,"step":0.5,"unit":"s"},
    {"k":"scrollSpeed","g":5,"ru":"Скорость прокрутки Kitty","en":"Wheel scroll multiplier","lo":0.5,"hi":15,"step":0.5,"unit":""},
    {"k":"inactiveText","g":5,"ru":"Текст неактивных разделений Kitty","en":"Inactive split text opacity","lo":40,"hi":100,"step":1,"unit":"%"},
    {"k":"tabsSide","g":5,"ru":"Расположение вкладок","en":"Tab bar edge","r":["Сверху","Снизу"],"e":["Top","Bottom"]},
    {"k":"tabsMin","g":5,"ru":"Вкладок до появления панели","en":"Minimum tabs for tab bar","lo":1,"hi":6,"step":1,"unit":""},
    {"k":"tabsGap","g":5,"ru":"Боковые поля вкладок","en":"Tab bar margin","lo":0,"hi":40,"step":0.5,"unit":"pt"},
    {"k":"alpha","g":6,"ru":"Непрозрачность дока и панели","en":"Dock and panel opacity","lo":25,"hi":100,"step":1,"unit":"%"},
    {"k":"radius","g":6,"ru":"Радиус углов","en":"Corner radius","lo":0,"hi":42,"step":1,"unit":"px"},
    {"k":"liquid","g":6,"ru":"Блики и стеклянные кромки","en":"Glints and glass edges"},
    {"k":"blur","g":6,"ru":"Запрашивать размытие у композитора","en":"Request compositor blur"},
    {"k":"follow","g":6,"ru":"Блик следует за мышью","en":"Highlight follows the pointer"},
    {"k":"shine","g":6,"ru":"Яркость бликов","en":"Highlight strength","lo":0,"hi":100,"step":1,"unit":"%"},
    {"k":"bend","g":6,"ru":"Преломление обоев по краям","en":"Wallpaper refraction","lo":0,"hi":100,"step":1,"unit":"%"},
    {"k":"layerAlpha","g":6,"ru":"Непрозрачность окон Kyrina","en":"Kyrina window opacity","lo":45,"hi":100,"step":1,"unit":"%"},
    {"k":"dim","g":6,"ru":"Затемнение за окнами","en":"Backdrop dimming","lo":0,"hi":75,"step":1,"unit":"%"},
    {"k":"contrast","g":6,"ru":"Отключить прозрачность оболочки","en":"Reduce shell transparency"},
    {"k":"frameInset","g":6,"ru":"Отступ внутренней кромки","en":"Inner rim inset","lo":1,"hi":7,"step":1,"unit":"px"},
    {"k":"frameLight","g":6,"ru":"Яркость внутренней кромки","en":"Inner rim intensity","lo":0,"hi":50,"step":1,"unit":"%"},
    {"k":"shineSpan","g":6,"ru":"Ширина блика","en":"Highlight width","lo":30,"hi":360,"step":5,"unit":"px"},
    {"k":"dispersion","g":6,"ru":"Разделение цветов на краях","en":"Edge color separation","lo":0,"hi":35,"step":1,"unit":"%"},
    {"k":"lensWidth","g":6,"ru":"Ширина преломления","en":"Refraction width","lo":20,"hi":140,"step":1,"unit":"%"},
    {"k":"glowRange","g":6,"ru":"Радиус подсветки мыши","en":"Pointer glow radius","lo":50,"hi":400,"step":5,"unit":"px"},
    {"k":"panelTint","g":6,"ru":"Оттенок поверхностей","en":"Surface accent mix","lo":0,"hi":30,"step":0.5,"unit":"%"},
    {"k":"cardFill","g":6,"ru":"Плотность карточек","en":"Card opacity","lo":3,"hi":30,"step":1,"unit":"%"},
    {"k":"osd","g":7,"ru":"Индикаторы звука и яркости","en":"Volume and brightness indicators"},
    {"k":"quiet","g":7,"ru":"Не беспокоить","en":"Do not disturb"},
    {"k":"notifyTime","g":7,"ru":"Длительность баннера","en":"Banner duration","lo":2,"hi":15,"step":1,"unit":"s"},
    {"k":"showTimer","g":7,"ru":"Показывать таймер в центре управления","en":"Show timer in controls"},
    {"k":"focusMinutes","g":7,"ru":"Работа","en":"Focus","lo":5,"hi":90,"step":5,"unit":"min"},
    {"k":"breakMinutes","g":7,"ru":"Отдых","en":"Break","lo":1,"hi":30,"step":1,"unit":"min"},
    {"k":"toastTime","g":7,"ru":"Длительность индикаторов","en":"Indicator duration","lo":500,"hi":5000,"step":50,"unit":"ms"},
    {"k":"toastWidth","g":7,"ru":"Ширина баннеров","en":"Banner width","lo":260,"hi":560,"step":5,"unit":"px"},
    {"k":"focusQuiet","g":7,"ru":"Скрывать уведомления при фокусе","en":"Silence notifications during focus"},
    {"k":"autoBreak","g":7,"ru":"Автоматически начинать перерыв","en":"Start breaks automatically"},
    {"k":"promptStyle","g":10,"ru":"Командная строка","en":"Prompt","r":["Fish","Путь","user@host","Git"],"e":["Fish","Path","user@host","Git"]},
    {"k":"greeting","g":10,"ru":"Приветствие при запуске","en":"Show greeting"},
    {"k":"clockPrompt","g":10,"ru":"Часы справа от команды","en":"Time on the right"},
    {"k":"hints","g":10,"ru":"Подсказки Fish","en":"Fish suggestions"},
    {"k":"fishKeys","g":10,"ru":"Клавиши редактирования","en":"Editing keys","r":["Как в Fish","Emacs","Vi","Гибрид"],"e":["Fish default","Emacs","Vi","Hybrid"]},
    {"k":"fishSymbol","g":10,"ru":"Символ ввода","en":"Prompt symbol","r":["❯","›","→","λ","»"],"e":["❯","›","→","λ","»"]},
    {"k":"fishDepth","g":10,"ru":"Символов в имени папки, 0 — целиком","en":"Directory name length, 0 for full path","lo":0,"hi":12,"step":1,"unit":""},
    {"k":"fishGitDirty","g":10,"ru":"Показывать изменения Git","en":"Show Git changes"},
    {"k":"fishGitNew","g":10,"ru":"Учитывать новые файлы Git","en":"Include untracked files"},
    {"k":"fishWrap","g":10,"ru":"Команда на новой строке","en":"Two-line prompt"},
    {"k":"fishPrivate","g":10,"ru":"Не читать и не сохранять историю Fish","en":"Skip reading and saving Fish history"},
    {"k":"fishColor","g":10,"ru":"Цвет приглашения","en":"Prompt color","r":["Акцент","Зелёный","Жёлтый","Лиловый","Обычный"],"e":["Accent","Green","Yellow","Magenta","Default"]},
    {"k":"fishSuggestColor","g":10,"ru":"Цвет подсказок","en":"Suggestion color","r":["Как в Fish","Серый","Синий","Бирюза"],"e":["Fish default","Gray","Blue","Cyan"]}
]
var indexByKey=catalog.reduce((x,d)=>{x[d.k]=d;return x},{})
function coerce(key,value,fallback){
    const d=indexByKey[key]
    if(!d)return value
    if(d.r)return Number.isInteger(value)&&value>=0&&value<d.r.length?value:fallback
    if(d.lo===undefined)return typeof value==="boolean"?value:fallback
    if(!Number.isFinite(value))return fallback
    const n=Math.max(d.lo,Math.min(d.hi,value))
    return Math.round((d.lo+Math.round((n-d.lo)/d.step)*d.step)*1000)/1000
}
function unitLabel(s,en){
    if(!s)return ""
    if(s==="%")return s
    return " "+(en?s:({ms:"мс",min:"мин",s:"с"})[s]||s)
}
function filtered(term,group,starred,favorites,groups){
    const words=term.toLowerCase().trim().split(/\\s+/)
    return catalog.filter(d=>{
        if(group>=0&&d.g!==group)return false
        if(starred&&!favorites.includes(d.k))return false
        const tokens=[d.ru,d.en,d.k,groups[d.g],["интерфейс окно масштаб appearance interface","панель bar panel","док dock","обои wallpaper","виджеты часы widgets clock","терминал kitty terminal","стекло liquid glass","сеанс session","quick","all","фиш fish shell терминал"][d.g],(d.r||[]).join(" "),(d.e||[]).join(" ")].join(" ").toLowerCase().replace(/ё/g,"е")
        return words.every(w=>tokens.includes(w.replace(/ё/g,"е")))
    })
}
function sizeBundle(n){
    const values=[
        [80,42,26,6,48,10,12,12,14,7,4],
        [92,44,38,8,72,12,13,14,16,9,7],
        [100,48,50,12,110,14,14,15,18,12,12],
        [118,60,64,14,132,17,16,17,22,15,14],
        [138,74,80,18,164,20,19,20,26,18,16]
    ][n]
    const keys=["uiScale","size","dockSize","dockSpace","clockSize","font","titleFont","barClockFont","traySize","rowGap","gap"]
    const patch={}
    if(values)keys.forEach((k,i)=>patch[k]=values[i])
    return patch
}
function sizeMatch(p,n){
    const patch=sizeBundle(n)
    return Object.keys(patch).every(k=>p[k]===patch[k])
}
function material(n){
    return [
        {liquid:true,blur:true,contrast:false,shine:78,bend:67,alpha:48,layerAlpha:71,dim:22,follow:true,dispersion:14},
        {liquid:true,blur:true,contrast:false,shine:34,bend:24,alpha:75,layerAlpha:88,dim:34,follow:false,dispersion:3},
        {liquid:false,blur:false,contrast:true,shine:0,bend:0,alpha:100,layerAlpha:100,dim:36,follow:false,dispersion:0}
    ][n]||{}
}
function place(n){
    return [
        {position:1,dock:true,dockEdge:0,autoHide:false,reserve:true,widgetPlace:1,dots:true,windowTitle:true},
        {position:0,dock:true,dockEdge:0,autoHide:true,reserve:false,widgetPlace:0,dots:true,windowTitle:false},
        {position:2,dock:true,dockEdge:1,autoHide:true,reserve:false,widgetPlace:2,dots:false,windowTitle:false}
    ][n]||{}
}
function merge(p,changes){
    const next=Object.assign({},p)
    let changed=false
    Object.keys(changes).forEach(k=>{
        if(!Object.prototype.hasOwnProperty.call(p,k))return
        const v=coerce(k,changes[k],p[k])
        if(p[k]!==v){next[k]=v;changed=true}
    })
    return changed?next:p
}
' > "$kyrina_stage/Logic.js"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
var paths={
    fish:"M2 6L7 10Q15 2 22 12Q15 22 7 14L2 18L3 12Z M16 10L16.2 10 M7 10L7 14",
    package:"M3 7L12 2L21 7V17L12 22L3 17Z M3 7L12 12L21 7 M12 12V22 M7.5 4.5L16.5 9.5",
    undo:"M9 5L3 11L9 17 M3 11H14Q21 11 21 19",
    redo:"M15 5L21 11L15 17 M21 11H10Q3 11 3 19",
    fave:"M12 3L15 9L22 10L17 15L18 22L12 18L6 22L7 15L2 10L9 9Z",
    expand:"M3 9V4H9 M15 4H21V10 M3 15V20H9 M15 20H21V15",
    drop:"M12 2C10 6 4 11 4 15A8 8 0 1 0 20 15C20 11 14 6 12 2Z M8 15Q8 18 11 18",
    bell:"M4 17Q6 14 6 10A6 6 0 0 1 18 10Q18 14 20 17Z M10 20Q12 23 14 20",
    star:"M12 2 Q13 11 22 12 Q13 13 12 22 Q11 13 2 12 Q11 11 12 2Z",
    apps:"M3 3H10V10H3Z M14 3H21V10H14Z M3 14H10V21H3Z M14 14H21V21H14Z",
    search:"M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0M15 15l6 6",
    tune:"M3 7H6M12 7H21M3 17H12M18 17H21M6 7a3 3 0 1 1 6 0 3 3 0 1 1-6 0M12 17a3 3 0 1 1 6 0 3 3 0 1 1-6 0",
    close:"M6 6L18 18M6 18L18 6",
    add:"M4 12H20M12 4V20", minus:"M5 12H19",
    time:"M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M12 6V12L16 14",
    prev:"M5 5V19M19 5V19L8 12Z",next:"M19 5V19M5 5V19L16 12Z",
    play:"M7 4V20L20 12Z",pause:"M8 5V19M16 5V19",
    song:"M9 17V5L20 3V15M9 17a3 3 0 1 1-6 0 3 3 0 1 1 6 0M20 15a3 3 0 1 1-6 0 3 3 0 1 1 6 0",
    down:"M5 9L12 16L19 9",up:"M5 15L12 8L19 15",
    left:"M15 5L8 12L15 19",right:"M9 5L16 12L9 19",
    pin:"M8 3H16L15 9L19 14H5L9 9ZM12 14V22",
    check:"M4 12L10 18L20 6",
    display:"M3 4H21V17H3ZM12 17V21M8 21H16",
    panel:"M3 4H21V20H3ZM9 4V20M5.8 8H6M5.8 12H6",
    dock:"M3 6H21V18H3ZM7 10V14M12 10V14M17 10V14",
    wallpaper:"M3 4H21V20H3ZM3 17L9 11L14 16L17 13L21 17M17 9a1.6 1.6 0 1 1-3.2 0 1.6 1.6 0 1 1 3.2 0",
    terminal:"M4 5L11 12L4 19M13 19H21",
    grid:"M3 4H14V12H3ZM18 4H21V12H18ZM3 16H8V20H3ZM12 16H21V20H12Z",
    moon:"M21 14A9.4 9.4 0 0 1 10 3A9.4 9.4 0 1 0 21 14Z",
    sun:"M16.5 12a4.5 4.5 0 1 1-9 0 4.5 4.5 0 1 1 9 0M12 1V4M12 20V23M1 12H4M20 12H23M4 4L6 6M18 18L20 20M4 20L6 18M18 6L20 4",
    audio:"M3 9H7L12 5V19L7 15H3ZM16 9Q19 12 16 15M19 5Q25 12 19 19",
    quiet:"M3 9H7L12 5V19L7 15H3ZM16 10L21 15M16 15L21 10",
    mic:"M9 5a3 3 0 1 1 6 0v6a3 3 0 1 1-6 0ZM5 11a7 7 0 0 0 14 0M12 18V22",
    wifi:"M2 8Q12 0 22 8M5 12Q12 6 19 12M8 16Q12 13 16 16M12 20h.1",
    blue:"M5 6L17 17L11 22V2L17 7L5 18",
    battery:"M2 6H20V18H2ZM23 10V14M6 10V14M10 10V14",
    stats:"M2 12H6L10 4L14 20L18 12H22",
    reset:"M4 11A8 8 0 1 1 6 18M4 4V11H11",
    window:"M3 5H21V19H3ZM3 10H21M6 7.5H7",
    folder:"M3 5H10L12 8H21V19H3Z"
}
function url(name,color) {
    return "data:image/svg+xml;utf8,"+encodeURIComponent(\'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path fill="none" stroke="\'+color+\'" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round" d="\'+(paths[name]||paths.star)+\'"/></svg>\')
}
' > "$kyrina_stage/Icons.js"; or exit 1
printf '%s' 'pragma Singleton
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
' > "$kyrina_stage/Desk.qml"; or exit 1
printf '%s' '#!/usr/bin/env python3
"""Read-only telemetry. Radio state is optional. No shell strings or network requests."""
import json, os, pathlib, shutil, subprocess, time
from pathlib import Path
def read(path, default=""):
    try:
        return Path(path).read_text().strip()
    except (OSError, UnicodeError):
        return default

def radio(args, yes, no):
    if not shutil.which(args[0]):
        return -1
    try:
        v = subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                           timeout=1.4, check=True, env={**os.environ,"LC_ALL":"C"}).stdout.strip()
        return 1 if yes in v else 0 if no in v else -1
    except (OSError,subprocess.SubprocessError):
        return -1

def stats():
    nums=list(map(int,read("/proc/stat").splitlines()[0].split()[1:9]))
    return sum(nums),nums[3]+nums[4]

last,idle=stats()
wifi=bt=-1
files=None
tick=0
while True:
    try:
        total,rest=stats()
        usage=round(100*(1-(rest-idle)/max(1,total-last)))
        last,idle=total,rest
        mem={l.split(":")[0]:int(l.split()[1]) for l in read("/proc/meminfo").splitlines() if l.startswith(("MemAvailable:","MemTotal:"))}
        ram=round(100*(1-mem["MemAvailable"]/mem["MemTotal"]))
        mins=int(float(read("/proc/uptime").split()[0])//60)
        bat=-1
        for device in Path("/sys/class/power_supply").glob("*"):
            if read(device/"type")=="Battery" and read(device/"capacity").isdigit():
                bat=int(read(device/"capacity"))
                break
        br=-1
        if shutil.which("brightnessctl"):
            for display in sorted(Path("/sys/class/backlight").glob("*")):
                high=read(display/"max_brightness")
                value=read(display/"brightness")
                if high.isdigit() and int(high)>0 and value.isdigit():
                    br=round(int(value)*100/int(high))
                    break
        if tick%2==0:
            wifi=radio(["nmcli","radio","wifi"],"enabled","disabled")
            bt=radio(["bluetoothctl","show"],"Powered: yes","Powered: no")
        print(json.dumps(dict(cpu=max(0,min(100,usage)),ram=ram,battery=bat,
            uptime=f"{mins//60} h {mins%60:02} min",brightness=br,wifi=wifi,bt=bt)),flush=True)
        if tick%4==0:
            folder=Path.home()/"Pictures"/"Wallpapers"
            pics=sorted(p.as_uri() for p in folder.glob("*") if p.is_file() and
                        p.suffix.lower() in {".jpg",".jpeg",".png",".webp"})[:96]
            if files!=pics:
                files=pics
                print(json.dumps({"photos":pics}),flush=True)
    except (OSError,ValueError,KeyError,IndexError,ZeroDivisionError):
        pass
    tick+=1
    time.sleep(3)
' > "$kyrina_stage/system.py"; or exit 1
printf '%s' 'import QtQuick
Text {
    color:Desk.fg
    font.family:"Inter"
    font.pixelSize:14
    font.weight:Font.Medium
    textFormat:Text.PlainText
    verticalAlignment:Text.AlignVCenter
    elide:Text.ElideRight
}
' > "$kyrina_stage/Txt.qml"; or exit 1
printf '%s' 'import QtQuick
import "Icons.js" as Icons
Image {
    property string glyph:"star"
    property color ink:Desk.fg
    property int px:19
    width:px; height:px
    sourceSize.width:px*2; sourceSize.height:px*2
    source:Icons.url(glyph,ink.toString())
    fillMode:Image.PreserveAspectFit
}
' > "$kyrina_stage/Glyph.qml"; or exit 1
printf '%s' 'import QtQuick
import "Build.js" as Build
Item {
    id:pane
    property color color:Desk.glass
    property real radius:Math.max(0,Math.min(width/2,height/2,Desk.p.radius))
    property bool optical:false
    property real aspect:1.77778
    property vector4d crop:Qt.vector4d(0,0,1,1)
    readonly property bool glossy:optical && Desk.p.liquid && !Desk.p.contrast
    readonly property real power:glossy?Desk.p.shine/100:0
    readonly property bool dynamicLight:Desk.p.follow && hover.hovered && Desk.p.motion>0
    readonly property point light:dynamicLight?hover.point.position:Qt.point(width*.27,-24)
    Behavior on color {ColorAnimation{duration:Desk.p.motion}}
    Behavior on radius {NumberAnimation{duration:Desk.p.motion;easing.type:Easing.OutCubic}}
    HoverHandler {id:hover;enabled:pane.glossy && Desk.p.follow}
    Rectangle {
        anchors.fill:parent;radius:pane.radius;color:pane.color
        border.color:Desk.line;border.width:Desk.p.border>0?1:0
    }
    Rectangle {
        anchors.fill:parent;radius:pane.radius;visible:pane.glossy;opacity:pane.power
        gradient:Gradient {
            GradientStop {position:0;color:"#42ffffff"}
            GradientStop {position:.14;color:"#17ffffff"}
            GradientStop {position:.55;color:"#02ffffff"}
            GradientStop {position:.95;color:Desk.alphaColor(Desk.accent,.064)}
            GradientStop {position:1;color:"#21ffffff"}
        }
    }
    Loader {
        id:effect
        anchors.fill:parent
        active:pane.glossy && Build.shader && pane.visible && width>2 && height>2
        sourceComponent:Component {
            Item {
                Backdrop {
                    id:scene
                    width:512;height:Math.max(64,Math.round(width/Math.max(.15,pane.aspect)))
                    small:true
                }
                ShaderEffectSource {
                    id:sampled
                    sourceItem:scene;hideSource:true;visible:false
                    textureSize:Qt.size(scene.width,scene.height)
                }
                ShaderEffect {
                    anchors.fill:parent
                    property var source:sampled
                    property vector2d bounds:Qt.vector2d(width,height)
                    property vector2d pointerPt:Qt.vector2d(pane.light.x,pane.light.y)
                    property vector4d region:pane.crop
                    property vector4d finish:Qt.vector4d(pane.radius,Desk.p.bend/100,pane.power,pane.dynamicLight?1:0)
                    property vector4d detail:Qt.vector4d(Desk.p.dispersion/100,Desk.p.lensWidth/100,Desk.p.glowRange,0)
                    property real picture:Desk.p.wallpaper===4?0:.71
                    fragmentShader:Qt.resolvedUrl("lens.frag.qsb")
                }
            }
        }
    }
    Rectangle {
        visible:pane.glossy && width>0 && height>0
        color:"transparent";anchors.fill:parent;anchors.margins:Desk.p.frameInset
        border.color:Desk.alphaColor(Desk.fg,Desk.p.frameLight/100*pane.power)
        radius:Math.max(0,pane.radius-Desk.p.frameInset)
    }
    Rectangle {
        visible:pane.glossy && width>0
        width:Math.max(0,Math.min(Desk.p.shineSpan,pane.width-2*pane.radius))
        x:Math.max(pane.radius,Math.min(pane.width-width-pane.radius,pane.light.x-width/2))
        height:1.35;y:1
        opacity:pane.power*(pane.dynamicLight ? .84:.46)
        gradient:Gradient {
            orientation:Gradient.Horizontal
            GradientStop {position:0;color:"#00ffffff"}
            GradientStop {position:.5;color:"white"}
            GradientStop {position:1;color:"#00ffffff"}
        }
        Behavior on x {NumberAnimation{duration:Desk.p.motion*.55;easing.type:Easing.OutQuad}}
    }
}
' > "$kyrina_stage/Surface.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
AbstractButton {
    id: button
    property string glyph:""
    property bool active:false
    property bool soft:false
    property string tip:""
    property int px:18
    readonly property color ink:active ? Desk.ink : (hovered||soft?Desk.accent:Desk.fg)
    implicitWidth:Math.max(34,inside.implicitWidth+(text?24:12))
    implicitHeight:36
    hoverEnabled:true
    focusPolicy:Qt.StrongFocus
    opacity:enabled?1:0.43
    Accessible.name:tip||text||glyph
    ToolTip {
        id:hint
        visible:button.hovered && button.tip.length>0
        delay:Math.max(0,Desk.p.tipDelay)
        width:Math.ceil(hintText.implicitWidth)+24
        height:Math.ceil(hintText.implicitHeight)+16
        x:Desk.p.position===2?-width-10:button.width+10
        y:Desk.p.position===1?button.height+10:(button.height-height)/2
        contentItem:Text {
            id:hintText
            text:button.tip
            wrapMode:Text.NoWrap
            color:Desk.fg
            font.pixelSize:12
        }
        background:Rectangle {radius:9;color:Desk.card;border.color:Desk.line}
    }
    scale:down?0.95:1
    Behavior on scale { NumberAnimation { duration:Desk.p.motion/2 } }
    background:Rectangle {
        radius:Math.min(Desk.p.radius, height/2,Desk.p.btnCurve)
        color:button.active?Desk.accent:button.hovered||button.soft?Desk.subtle:"transparent"
        border.width:button.visualFocus?2:0
        border.color:Desk.accent
        Behavior on color {ColorAnimation {duration:Desk.p.motion/2}}
    }
    contentItem:Item {
        Row {
            id:inside
            anchors.centerIn:parent
            spacing:7
            Glyph {visible:!!button.glyph;glyph:button.glyph;ink:button.ink;px:button.px;anchors.verticalCenter:parent.verticalCenter}
            Txt {visible:!!button.text;text:button.text;color:button.ink;font.pixelSize:13;font.weight:Font.DemiBold;anchors.verticalCenter:parent.verticalCenter}
        }
    }
}
' > "$kyrina_stage/Btn.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
Column {
    id:row
    width:parent.width
    property string label:""
    property string field:""
    property real lo:0
    property real hi:100
    property real step:1
    property real number:field?Desk.p[field]:0
    property string unit:"%"
    property bool custom:false
    readonly property var spec:field?Desk.specs[field]:null
    readonly property real lower:spec?spec.lo:lo
    readonly property real upper:spec?spec.hi:hi
    readonly property real increment:spec?spec.step:step
    readonly property string suffix:spec?Desk.unit(spec.unit):unit
    signal edited(real v)
    signal commit(real v)
    function submit(v,done){
        if(!Number.isFinite(v))return
        const value=field?Desk.normalized(field,v):Math.max(lower,Math.min(upper,v))
        if(!custom && field)Desk.set(field,value)
        edited(value)
        if(done)commit(value)
    }
    Row {
        width:parent.width;spacing:5
        visible:!!row.label
        Txt {
            width:Math.max(0,parent.width-reading.width-8)
            height:reading.height;text:row.label;wrapMode:Text.WordWrap;maximumLineCount:2
        }
        Txt {
            id:reading;height:26
            text:String(row.custom?Math.round(slide.value):row.number)+row.suffix
            color:Desk.accent;font.weight:Font.DemiBold
        }
    }
    Row {
        spacing:5;width:parent.width
        Btn {
            id:less;visible:!row.custom;width:28;height:30;glyph:"minus";px:14;soft:true
            enabled:row.number>row.lower
            autoRepeat:true
            tip:Desk.tr("Уменьшить","Decrease")+" · "+row.increment
            onClicked:row.submit(row.number-row.increment,true)
        }
        Slider {
            id:slide
            width:Math.max(32,parent.width-(row.custom?0:more.width+less.width+entry.width+15))
            height:30;padding:6
            from:row.lower;to:row.upper;stepSize:row.increment
            snapMode:Slider.SnapAlways
            value:row.number
            Accessible.name:row.label
            onMoved:row.submit(value,!pressed)
            onPressedChanged:if(!pressed)row.commit(value)
            background:Rectangle {
                x:slide.leftPadding;width:slide.availableWidth;height:7
                anchors.verticalCenter:parent.verticalCenter
                radius:5;color:Desk.card
                Rectangle {width:parent.width*slide.visualPosition;height:parent.height;radius:4;color:Desk.accent}
            }
            handle:Rectangle {
                x:slide.leftPadding+slide.visualPosition*(slide.availableWidth-width)
                anchors.verticalCenter:parent.verticalCenter
                width:17;height:17;radius:9;color:Desk.accent;border.width:3;border.color:Desk.bg
                scale:slide.pressed?1.25:1
                Behavior on scale {NumberAnimation{duration:Desk.p.motion/2}}
            }
        }
        Btn {
            id:more;visible:!row.custom;width:28;height:30;glyph:"add";px:14;soft:true
            enabled:row.number<row.upper
            autoRepeat:true
            tip:Desk.tr("Увеличить","Increase")+" · "+row.increment
            onClicked:row.submit(row.number+row.increment,true)
        }
        TextField {
            id:entry;visible:!row.custom;width:65;height:30;padding:4
            Accessible.name:row.label+" "+row.suffix
            selectByMouse:true;horizontalAlignment:TextInput.AlignHCenter
            font.pixelSize:13;color:Desk.fg
            background:Rectangle {
                color:Desk.card;radius:9;border.color:entry.activeFocus?Desk.accent:Desk.line
            }
            text:String(row.number)
            property bool dirty:false
            function refresh(){dirty=false;text=String(row.number)}
            function applyNumber(){
                if(!dirty)return
                const raw=text.trim().replace(",",".")
                if(raw.length)row.submit(Number(raw),true)
                refresh()
            }
            Connections {target:row;function onNumberChanged(){if(!entry.activeFocus||!entry.dirty)entry.refresh()}}
            onActiveFocusChanged:{if(activeFocus)selectAll();else applyNumber()}
            onTextEdited:dirty=true
            onAccepted:{applyNumber();focus=false}
            Keys.onEscapePressed:{refresh();focus=false}
            Keys.onUpPressed:{row.submit(row.number+row.increment,true);refresh()}
            Keys.onDownPressed:{row.submit(row.number-row.increment,true);refresh()}
            ToolTip.visible:hovered;hoverEnabled:true;ToolTip.delay:Desk.p.tipDelay
            ToolTip.text:row.lower+" – "+row.upper+row.suffix
        }
    }
}
' > "$kyrina_stage/Range.qml"; or exit 1
printf '%s' 'import QtQuick
Column {
    id: choice
    width:parent.width
    property string title:""
    property string field:""
    property var options:[]
    spacing:8
    Txt {visible:!!choice.title;text:choice.title;color:Desk.mute}
    Flow {
        width:parent.width;spacing:5
        Repeater {
            model:choice.options
            Btn {
                required property string modelData
                required property int index
                text:modelData;active:Desk.p[choice.field]===index
                soft:!active
                onClicked:Desk.set(choice.field,index)
            }
        }
    }
}
' > "$kyrina_stage/Choose.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
AbstractButton {
    id:flip
    width:parent.width
    implicitHeight:36
    property string field:""
    readonly property bool yes:!!Desk.p[field]
    hoverEnabled:true
    onClicked:Desk.set(field,!yes)
    contentItem:Item {
        Txt {width:parent.width-58;anchors.verticalCenter:parent.verticalCenter;text:flip.text;color:flip.hovered?Desk.accent:Desk.fg}
        Rectangle {
            anchors.right:parent.right;anchors.verticalCenter:parent.verticalCenter
            width:41;height:23;radius:12;color:flip.yes?Desk.accent:Desk.card
            border.color:flip.visualFocus?Desk.accent:Desk.line
            Rectangle {
                width:17;height:17;radius:9;y:3;x:flip.yes?21:3;color:flip.yes?Desk.ink:Desk.mute
                Behavior on x {NumberAnimation {duration:Desk.p.motion;easing.type:Easing.OutCubic}}
            }
        }
    }
}
' > "$kyrina_stage/Flip.qml"; or exit 1
printf '%s' 'import QtQuick
Txt {
    width:parent.width
    font.pixelSize:16
    font.weight:Font.DemiBold
    topPadding:10
    bottomPadding:2
}
' > "$kyrina_stage/Section.qml"; or exit 1
printf '%s' 'import QtQuick
Txt {
    width:parent.width
    color:Desk.mute
    font.pixelSize:13
    wrapMode:Text.WordWrap
    elide:Text.ElideNone
    lineHeight:1.2
}
' > "$kyrina_stage/Hint.qml"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
// Landscape in logical coordinates. Deterministic on resize.
function draw(c,w,h,n,small) {
    if(w<1||h<1)return
    let seed=82+n*727
    function rand(){seed=seed*16807%2147483647;return seed/2147483647}
    const palettes=[
      ["#12122f","#51477e","#b983a7","#ffc89f","#fff0cd","#825e90","#554979","#3c3765","#231f44","#121429","#0c0d20"],
      ["#31203e","#a64969","#ef8264","#ffce90","#fff1be","#c1696e","#a04d64","#693b59","#40253e","#25152c","#160f22"],
      ["#071a32","#185468","#63949b","#ffdeb1","#edffe7","#537783","#34566d","#233e53","#152e40","#091e30","#061323"]
    ]
    const p=palettes[n]||palettes[0]
    const mx=[.70,.31,.68][n]*w,my=h*[.35,.37,.31][n],r=Math.min(w,h)*.107
    const g=c.createLinearGradient(0,0,0,h)
    g.addColorStop(0,p[0]);g.addColorStop(.32,p[1]);g.addColorStop(.52,p[2]);g.addColorStop(.66,p[3])
    g.addColorStop(.70,p[2]);g.addColorStop(.85,p[6]);g.addColorStop(1,p[9])
    c.fillStyle=g;c.fillRect(0,0,w,h)
    function circle(x,y,rad,ink){c.fillStyle=ink;c.beginPath();c.arc(x,y,rad,0,Math.PI*2,false);c.fill()}
    let halo=c.createRadialGradient(mx,my,r*.5,mx,my,r*4)
    halo.addColorStop(0,"rgba(255,211,169,0.52)");halo.addColorStop(1,"rgba(255,197,144,0)")
    circle(mx,my,r*4,halo)
    for(let i=0;i<430;i++){
        let x=w*rand(),y=rand()*h*.45,d=rand()
        const sparkle=rand()
        if(small && i%6)continue
        c.globalAlpha=(1-y/h*2)*(.25+sparkle*.7)
        circle(x,y,(.0005+d*.00125)*h,p[4])
        if(d>.966){c.fillRect(x-h*.003,y,h*.006,h*.0006);c.fillRect(x,y-h*.004,h*.0006,h*.008)}
    }
    c.globalAlpha=1
    circle(mx,my,r,p[4])
    for(let j=0;j<44;j++){
        const x=rand()*w,y=h*(.29+.25*rand())
        c.fillStyle=p[3];c.globalAlpha=.13
        c.beginPath();c.moveTo(x,y);c.quadraticCurveTo(x+w*.072,y-h*.013,x+w*.2,y-h*.012);c.lineTo(x+w*.038,y+h*.002);c.fill()
    }
    c.globalAlpha=1
    function fir(x,y,d){
        c.beginPath();c.moveTo(x,y-d)
        for(let i=1;i<=6;i++){c.lineTo(x+d*i*.033,y-d*(.91-i*.15));c.lineTo(x+d*i*.015,y-d*(.95-i*.15))}
        c.lineTo(x,y+d*.05)
        for(let i=6;i>=1;i--){c.lineTo(x-d*i*.033,y-d*(.91-i*.15));c.lineTo(x-d*i*.015,y-d*(.95-i*.15))}
        c.fill()
    }
    function ridge(i,level,rough,trees) {
        let y=[0,0,0,0,0,0,0,0,0]
        for(let j=0;j<y.length;j++)y[j]=rand()*.10
        for(let pass=0;pass<7;pass++){
            let z=[]
            for(let j=1;j<y.length;j++)z.push(y[j-1],(y[j-1]+y[j])/2+(rand()-.5)*rough*Math.pow(.56,pass))
            z.push(y[y.length-1]);y=z
        }
        const stride=small?8:1
        let line=[]
        for(let j=0;j<y.length;j+=stride){
            const t=j/(y.length-1)
            line.push([w*t,h*(level+y[j]-.16*Math.pow(Math.abs(2*t-1),2)+Math.sin(t*8+i)*.035)])
        }
        c.fillStyle=p[i]
        c.beginPath();c.moveTo(0,h)
        for(let j=0;j<line.length;j++)c.lineTo(line[j][0],line[j][1])
        c.lineTo(w,h);c.closePath();c.fill()
        if(trees&&!small){
            for(let j=0;j<line.length;j++)if(rand()<.64)fir(line[j][0],line[j][1]+h*.008,h*trees*(.20+rand()*.84))
        }
    }
    c.save();c.beginPath();c.rect(0,0,w,h*.666);c.clip()
    ridge(5,.459,.105,0);ridge(6,.535,.083,0);ridge(7,.608,.064,.034)
    c.restore()
    for(let i=0;i<(small?55:900);i++){
        const t=rand(),x=rand()*w,y=h*(.666+.34*t)
        c.fillStyle=Math.abs(x-mx)<r*(.35+t*1.4)*rand()?p[4]:p[6]
        c.globalAlpha=.14+rand()*.33
        c.fillRect(x,y,(.003+rand()*.041)*w,h*.00125)
    }
    c.globalAlpha=1
    ridge(8,.81,.065,.075);ridge(9,.93,.085,.13);ridge(10,1.04,.078,.24)
    c.strokeStyle=p[8];c.lineWidth=h*.0023
    for(let j=0;j<7;j++){
        const x=mx+r*(1.05+rand()*1.35),y=my+r*(rand()-.6),d=h*(.004+rand()*.006)
        c.beginPath();c.moveTo(x-d,y-d*.45);c.quadraticCurveTo(x,y-d*.25,x,y+d*.22);c.quadraticCurveTo(x+d*.5,y-d*.42,x+d,y-d*.33);c.stroke()
    }
}

// Nacre. Draw once per resize in 1600 x 1000 design space.
function silk(c,w,h,style,small){
    if(w<=0||h<=0)return
    c.save()
    c.scale(w/1600,h/1000)
    const warm=style===6
    const sky=warm?["#492044","#9c5054","#f5a569","#ffa6a7","#5e234d"]:["#141d46","#244086","#6580e9","#9a7cce","#130f47"]
    function ramp(x0,y0,x1,y1,stops){
        const g=c.createLinearGradient(x0,y0,x1,y1)
        stops.forEach((t,i)=>g.addColorStop(i/(stops.length-1),t))
        return g
    }
    c.fillStyle=ramp(140,0,1400,1000,sky)
    c.fillRect(0,0,1600,1000)
    function bloom(x,y,r,ink){
        const g=c.createRadialGradient(x,y,0,x,y,r)
        g.addColorStop(0,ink);g.addColorStop(1,"rgba(240,220,255,0)")
        c.fillStyle=g;c.fillRect(x-r,y-r,r*2,r*2)
    }
    bloom(1310,170,830,warm?"rgba(255,223,160,.8)":"rgba(170,240,255,.95)")
    bloom(300,620,820,warm?"rgba(255,124,128,.8)":"rgba(216,131,255,.74)")
    const pearl=warm?["#fff8dc","#ffc787","#fa8a69","#c43760","#541748","#240e31"]:["#e0ffff","#80e1ff","#7787fc","#633bcb","#28166a","#0c1039"]
    const violet=warm?["#ffdbed","#ff96a6","#fa685b","#a02853","#401434","#190e29"]:["#fff7fb","#deb0ff","#9c72fa","#5431c7","#1c236a","#070e29"]
    function fold(x,y,angle,sx,sy,p){
        c.save();c.translate(x,y);c.rotate(angle);c.scale(sx,sy)
        function edge(d){
            c.beginPath();c.moveTo(-1300,520+d)
            c.bezierCurveTo(-650,220+d*.8,-355,-420+d*1.5,152,-118+d)
            c.bezierCurveTo(540,110+d*.62,700,25+d*.6,1340,-400+d)
        }
        edge(0);c.lineTo(1580,1900);c.lineTo(-1450,1900);c.closePath()
        c.fillStyle=ramp(-180,-255,60,535,p);c.fill()
        c.save();c.clip()
        bloom(290,-120,630,warm?"rgba(255,240,190,.61)":"rgba(95,218,255,.54)")
        bloom(-340,170,620,warm?"rgba(255,118,96,.52)":"rgba(186,118,255,.46)")
        c.restore()
        const steps=small?12:46
        for(let i=steps;i>=0;i--){
            edge(i*i/(steps*steps)*130)
            c.strokeStyle="rgba(255,253,246,"+(.022+.11*Math.pow(1-i/steps,7))+")"
            c.lineWidth=i===0?2.8:1;c.stroke()
        }
        c.restore()
    }
    fold(1250,456,-.65,1.22,1.06,pearl)
    fold(380,598,.65,-1.05,1.02,violet)
    fold(1110,836,-.25,1,1.28,violet)
    fold(410,1030,.34,1.09,1,pearl)
    c.restore()
}
' > "$kyrina_stage/Scene.js"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/Backdrop.qml"; or exit 1
printf '%s' 'import QtQuick
Surface {
    id:media
    width:parent.width
    height:110
    readonly property var current:Desk.player
    Row {
        anchors.fill:parent;anchors.margins:14;spacing:12
        Rectangle {
            width:82;height:82;radius:15;clip:true
            gradient:Gradient {
                GradientStop {position:0;color:Desk.accent}
                GradientStop {position:1;color:Desk.bg}
            }
            Glyph {anchors.centerIn:parent;glyph:"song";ink:Desk.fg;px:28}
            Image {anchors.fill:parent;source:media.current?.trackArtUrl||"";asynchronous:true;sourceSize.width:180;fillMode:Image.PreserveAspectCrop}
        }
        Column {
            width:parent.width-94
            spacing:3
            Txt {width:parent.width;text:media.current?.trackTitle||Desk.tr("Нет воспроизведения","Nothing playing");font.weight:Font.Bold;font.pixelSize:15}
            Txt {width:parent.width;color:Desk.mute;text:media.current?.trackArtist||media.current?.identity||Desk.tr("Запустите плеер с MPRIS","Open an MPRIS player");font.pixelSize:13}
            Row {
                spacing:5
                Btn {glyph:"prev";enabled:media.current?.canGoPrevious??false;onClicked:media.current.previous()}
                Btn {glyph:media.current?.isPlaying?"pause":"play";active:true;enabled:media.current?.canTogglePlaying??false;onClicked:media.current.togglePlaying()}
                Btn {glyph:"next";enabled:media.current?.canGoNext??false;onClicked:media.current.next()}
            }
        }
    }
}
' > "$kyrina_stage/Player.qml"; or exit 1
printf '%s' 'import QtQuick
Surface {
    width:parent.width;height:90
    Column {
        anchors.fill:parent;anchors.margins:15;spacing:10
        Row {
            width:parent.width
            Txt {width:parent.width*.33;text:"CPU   "+Desk.sys.cpu+"%";color:Desk.accent}
            Txt {width:parent.width*.33;text:"RAM   "+Desk.sys.ram+"%"}
            Txt {width:parent.width*.34;text:Desk.sys.uptime;horizontalAlignment:Text.AlignRight;color:Desk.mute;font.pixelSize:12}
        }
        Row {
            width:parent.width;height:31;spacing:3
            Repeater {
                model:30
                Rectangle {
                    required property int index
                    width:(parent.width-87)/30
                    height:Math.max(3,(Desk.graph[index-(30-Desk.graph.length)]||0)*.31)
                    anchors.bottom:parent.bottom
                    color:Desk.accent;radius:3;opacity:.3+.7*index/29
                    Behavior on height {NumberAnimation {duration:Desk.p.motion}}
                }
            }
        }
    }
}
' > "$kyrina_stage/Metrics.qml"; or exit 1
printf '%s' 'import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    id:desktop
    color:"transparent"
    anchors {top:true;bottom:true;left:true;right:true}
    visible:Desk.p.wallpaper!==4 || Desk.p.widget || Desk.p.track || Desk.p.resources
    WlrLayershell.layer:WlrLayer.Background
    WlrLayershell.namespace:"kyrina-desktop"
    exclusionMode:ExclusionMode.Ignore
    mask:Region {item:widgets}
    Backdrop {anchors.fill:parent;visible:Desk.p.wallpaper!==4}
    Column {
        id:widgets
        width:Math.min(Desk.p.widgetWidth,desktop.width*.56);spacing:Desk.p.widgetGap
        x:Desk.p.widgetPlace===1?(parent.width-width)/2:Desk.p.widgetPlace===2?parent.width-width-parent.width*Desk.p.widgetX/100:parent.width*Desk.p.widgetX/100
        y:Math.max(0,Math.min(parent.height-height,Math.max(0,parent.height-height)*Desk.p.widgetY/100))
        Behavior on x {NumberAnimation{duration:Desk.p.motion;easing.type:Easing.OutCubic}}
        Behavior on y {NumberAnimation{duration:Desk.p.motion;easing.type:Easing.OutCubic}}
        Column {
            width:parent.width
            visible:Desk.p.widget
            opacity:Desk.p.clockOpacity/100
            spacing:2
            Txt {
                width:parent.width;text:Desk.p.clockSeconds?Desk.withSeconds:Desk.hhmm;color:"#fffdfb"
                font.weight:[Font.Thin,Font.Light,Font.Normal,Font.Bold][Desk.p.clockWeight];font.pixelSize:Desk.p.clockSize;font.letterSpacing:Desk.p.tracking
                horizontalAlignment:Desk.p.widgetPlace===1?Text.AlignHCenter:Text.AlignLeft
                fontSizeMode:Text.HorizontalFit;minimumPixelSize:30
                style:Text.Raised;styleColor:"#42121321"
            }
            Txt {
                visible:Desk.p.dateVisible;width:parent.width;text:Desk.p.dateCaps?Desk.day.toUpperCase():Desk.day;font.letterSpacing:Desk.p.dateSpace;font.pixelSize:Desk.p.dateFont
                fontSizeMode:Text.HorizontalFit;minimumPixelSize:10
                horizontalAlignment:Desk.p.widgetPlace===1?Text.AlignHCenter:Text.AlignLeft
                font.weight:Font.DemiBold;color:"white";bottomPadding:18
                style:Text.Raised;styleColor:"#88202030"
            }
            TapHandler {onTapped:Desk.show("hub",desktop.screen)}
        }
        Player {visible:Desk.p.track && !!Desk.player; color:Desk.solid}
        Metrics {visible:Desk.p.resources;color:Desk.solid}
    }
}
' > "$kyrina_stage/Desktop.qml"; or exit 1
printf '%s' 'import QtQuick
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
                            text:bar.vertical?clockText.split(":").join("\\n").replace(" ","\\n"):clockText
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
' > "$kyrina_stage/Bar.qml"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/Dock.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import Quickshell
import "Logic.js" as Logic
Column {
    id:launch
    required property var monitor
    property var filtered: Logic.matches(Desk.apps,query.text,Desk.p.pins)
    spacing:10
    function reset(){query.clear();list.currentIndex=0;query.forceActiveFocus()}
    function act(){const app=filtered[list.currentIndex];if(app)Desk.runApp(app)}
    Rectangle {
        width:parent.width;height:55;radius:Math.min(18,Desk.p.radius);color:Desk.card
        Glyph {x:17;anchors.verticalCenter:parent.verticalCenter;glyph:"search";ink:Desk.accent;px:22}
        TextField {
            id:query
            anchors.fill:parent;anchors.leftMargin:47;anchors.rightMargin:12
            placeholderText:Desk.tr("Название приложения…","Search applications…")
            color:Desk.fg;placeholderTextColor:Desk.mute
            font.pixelSize:18;selectionColor:Desk.accent;selectedTextColor:Desk.ink
            background:null
            onTextChanged:list.currentIndex=0
            Keys.onDownPressed:list.incrementCurrentIndex()
            Keys.onUpPressed:list.decrementCurrentIndex()
            Keys.onReturnPressed:launch.act()
            Keys.onEnterPressed:launch.act()
            Keys.onEscapePressed:Desk.dismiss()
        }
    }
    Flow {
        width:parent.width;spacing:6
        Btn {glyph:"terminal";text:"Fish";soft:true;onClicked:Desk.terminal()}
        Btn {glyph:"grid";text:Desk.tr("Окна","Windows");onClicked:Desk.show("windows",launch.monitor)}
        Btn {glyph:"tune";text:Desk.tr("Настройки","Settings");onClicked:Desk.show("settings",launch.monitor)}
    }
    ListView {
        id:list
        onCountChanged:if(count && currentIndex<0)currentIndex=0
        width:parent.width;height:Math.max(110,launch.height-y-52)
        clip:true;model:launch.filtered
        keyNavigationWraps:true
        boundsBehavior:Flickable.StopAtBounds
        ScrollBar.vertical:ScrollBar{}
        currentIndex:0
        Txt {visible:list.count===0;anchors.centerIn:parent;text:Desk.tr("Совпадений нет","No matches");color:Desk.mute}
        delegate:Rectangle {
            id:row
            required property var modelData
            required property int index
            readonly property bool pinned:Desk.p.pins.includes(modelData.id)
            width:list.width-10;height:Desk.p.searchHeight;radius:Math.min(Desk.p.radius,14)
            color:ListView.isCurrentItem?Desk.subtle:over.hovered?Desk.card:"transparent"
            Item {
                anchors.fill:parent;anchors.rightMargin:62
                Image {
                    x:12;anchors.verticalCenter:parent.verticalCenter;width:Math.min(Desk.p.searchHeight-6,Desk.p.searchIcon);height:width
                    source:Quickshell.iconPath(row.modelData.icon,"application-x-executable")
                    sourceSize.width:width*2;sourceSize.height:height*2
                }
                Column {
                    anchors.left:parent.left;anchors.leftMargin:Desk.p.searchIcon+24;anchors.verticalCenter:parent.verticalCenter
                    width:parent.width-Desk.p.searchIcon-29;spacing:3
                    Txt {text:row.modelData.name;width:parent.width;font.weight:Font.DemiBold}
                    Txt {visible:Desk.p.searchDetail;text:row.modelData.genericName||row.modelData.id;width:parent.width;font.pixelSize:12;color:Desk.mute}
                }
                HoverHandler {id:over}
                TapHandler {onTapped:Desk.runApp(row.modelData)}
                TapHandler {acceptedButtons:Qt.RightButton;onTapped:if(row.pinned || Desk.p.pins.length<8)Desk.pin(row.modelData)}
            }
            Btn {
                anchors.right:parent.right;anchors.rightMargin:9;anchors.verticalCenter:parent.verticalCenter
                glyph:"pin";active:row.pinned;enabled:row.pinned||Desk.p.pins.length<8
                tip:row.pinned?Desk.tr("Открепить","Unpin"):Desk.tr("Закрепить в доке","Pin to dock")
                onClicked:Desk.pin(row.modelData)
            }
        }
    }
    Hint {text:Desk.tr("↑ ↓  выбор     Enter  запуск     Esc  закрыть     ·     В доке ","↑ ↓  select     Enter  open     Esc  close     ·     Pinned ")+Desk.p.pins.length+"/8"}
}
' > "$kyrina_stage/Launcher.qml"; or exit 1
printf '%s' 'import QtQuick
import "Logic.js" as Logic
Surface {
    id:cal
    width:parent.width;height:275;color:Desk.card
    property int shift:0
    // Read the system date on every open and update at minute boundaries.
    property date clockNow:new Date()
    onVisibleChanged:if(visible){clockNow=new Date();shift=0}
    Timer {interval:30000;running:cal.visible;repeat:true;onTriggered:cal.clockNow=new Date()}
    readonly property date first:new Date(clockNow.getFullYear(),clockNow.getMonth()+shift,1)
    Column {
        anchors.fill:parent; anchors.margins:15; spacing:6
        Row {
            width:parent.width;spacing:4
            Txt {
                width:parent.width-116; height:36
                font.pixelSize:17;font.weight:Font.DemiBold
                text:Qt.locale(Desk.english?"en_US":"ru_RU").toString(cal.first,"MMMM yyyy")
            }
            Btn {glyph:"left";onClicked:cal.shift--}
            Btn {glyph:"time";tip:Desk.tr("Сегодня","Today");onClicked:cal.shift=0}
            Btn {glyph:"right";onClicked:cal.shift++}
        }
        Grid {
            width:parent.width;columns:7
            Repeater {
                model:Desk.english?["M","T","W","T","F","S","S"]:["Пн","Вт","Ср","Чт","Пт","Сб","Вс"]
                Txt {
                    required property string modelData
                    text:modelData;color:Desk.mute;width:parent.width/7;height:28;horizontalAlignment:Text.AlignHCenter;font.pixelSize:12
                }
            }
            Repeater {
                model:Logic.calendar(cal.first.getFullYear(),cal.first.getMonth())
                Item {
                    id:day
                    required property int modelData
                    readonly property bool current:cal.shift===0 && modelData===cal.clockNow.getDate()
                    width:parent.width/7;height:29
                    Rectangle {anchors.centerIn:parent;width:28;height:28;radius:14;color:Desk.accent;visible:day.current}
                    Txt {anchors.centerIn:parent;text:day.modelData||"";font.pixelSize:13;color:day.current?Desk.ink:Desk.fg}
                }
            }
        }
    }
}
' > "$kyrina_stage/CalendarBox.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import Quickshell
Flickable {
    id:hub
    required property var monitor
    clip:true
    boundsBehavior:Flickable.StopAtBounds
    contentHeight:main.implicitHeight+12
    ScrollBar.vertical:ScrollBar{}
    Column {
        id:main
        width:hub.width-10;spacing:13
        Row {
            width:parent.width
            Column {
                width:parent.width-86;spacing:3
                Txt {text:Desk.hhmm;font.pixelSize:32;font.weight:Font.DemiBold}
                Txt {width:parent.width;text:Desk.day;color:Desk.mute}
            }
            Btn {glyph:"apps";tip:Desk.tr("Приложения","Apps");onClicked:Desk.show("apps",hub.monitor)}
            Btn {glyph:"tune";active:true;tip:Desk.tr("Настройки","Settings");onClicked:Desk.show("settings",hub.monitor)}
        }
        Flow {
            width:parent.width;spacing:6
            Btn {
                visible:Desk.sys.wifi>=0
                active:Desk.sys.wifi===1;soft:!active;glyph:"wifi";text:"Wi-Fi"
                onClicked:Desk.adjust(["nmcli","radio","wifi",active?"off":"on"])
            }
            Btn {
                visible:Desk.sys.bt>=0
                active:Desk.sys.bt===1;soft:!active;glyph:"blue";text:"Bluetooth"
                onClicked:Desk.adjust(["bluetoothctl","power",active?"off":"on"])
            }
            Btn {
                active:Desk.p.light;soft:!active;glyph:active?"sun":"moon"
                text:Desk.p.light?Desk.tr("Светлая","Light"):Desk.tr("Тёмная","Dark")
                onClicked:Desk.set("light",!Desk.p.light)
            }
        }
        Row {
            spacing:6
            Btn {soft:true;glyph:"window";text:Desk.tr("Окна","Windows")+"  "+Wm.windows.length;onClicked:Desk.show("windows",hub.monitor)}
            Btn {visible:!!Wm.niri;glyph:"grid";soft:true;text:Desk.tr("Обзор Niri","Niri overview");onClicked:{Desk.dismiss();Wm.perform("overview")}}
        }
        Hint {visible:!!Wm.issue || !Wm.ready;text:Wm.issue||Wm.name+Desk.tr(" · ожидание подключения"," · connecting")}
        Hint {visible:!!Desk.error;text:Desk.error}
        Row {
            width:parent.width;spacing:10
            Btn {
                glyph:Desk.sound?.muted?"quiet":"audio";soft:true;enabled:!!Desk.sound
                onClicked:Desk.sound.muted=!Desk.sound.muted
            }
            Range {
                width:parent.width-96;enabled:!!Desk.sound
                number:Math.round((Desk.sound?.volume??0)*100)
                label:Desk.sound?Desk.tr("Звук","Volume"):"PipeWire —"
                custom:true
                onEdited:v=>Desk.volume(v/100)
            }
            Btn {
                enabled:!!Desk.voice;glyph:"mic";active:!!Desk.voice && !Desk.voice.muted
                tip:Desk.tr("Микрофон","Microphone")
                onClicked:Desk.voice.muted=!Desk.voice.muted
            }
        }
        Range {
            visible:Desk.sys.brightness>=0
            lo:5;number:Math.max(5,Desk.sys.brightness);custom:true;label:Desk.tr("Яркость","Brightness")
            onCommit:v=>Desk.adjust(["brightnessctl","set",Math.round(v)+"%"])
        }
        Surface {
            visible:Desk.p.showTimer
            width:parent.width;height:66;color:Desk.card;radius:18
            Row {
                anchors.centerIn:parent;width:parent.width-20;spacing:6
                Btn {glyph:"time";soft:true;onClicked:{Desk.clearTimer();Desk.resting=!Desk.resting}}
                Column {
                    width:parent.width-132
                    Txt {text:Desk.resting?Desk.tr("Перерыв","Break"):Desk.tr("Фокус","Focus");color:Desk.mute;font.pixelSize:12}
                    Txt {text:Desk.countdown;font.weight:Font.DemiBold;font.pixelSize:20}
                }
                Btn {glyph:Desk.running?"pause":"play";active:true;onClicked:Desk.toggleTimer()}
                Btn {glyph:"reset";onClicked:Desk.clearTimer()}
            }
        }
        Row {
            visible:Desk.receive;spacing:5;width:parent.width
            Btn {glyph:"bell";active:!Desk.p.quiet;text:Desk.p.quiet?Desk.tr("Тишина","Quiet"):Desk.tr("Уведомления","Notifications");onClicked:Desk.set("quiet",!Desk.p.quiet)}
            Btn {visible:Desk.notices.length>0;glyph:"close";text:Desk.tr("Очистить","Clear");onClicked:Desk.notices.slice().forEach(n=>{if(n?.tracked)n.dismiss()})}
        }
        Repeater {
            model:Desk.notices
            Rectangle {
                id:notice
                required property var modelData
                width:parent.width;height:Math.max(66,message.implicitHeight+22);radius:15;color:Desk.card
                Column {
                    id:message;x:12;y:10;width:parent.width-56;spacing:4
                    Txt {text:notice.modelData.appName||"";font.pixelSize:11;color:Desk.accent;width:parent.width}
                    Txt {text:notice.modelData.summary||"";width:parent.width;font.weight:Font.DemiBold}
                    Hint {text:notice.modelData.body||"";maximumLineCount:4}
                }
                Btn {glyph:"close";anchors.right:parent.right;onClicked:notice.modelData.dismiss()}
            }
        }
        Player {visible:!!Desk.player;color:Desk.card}
        Flow {
            visible:Desk.players.length>1
            width:parent.width
            Repeater {
                model:Desk.players
                Btn {
                    required property var modelData
                    text:modelData.identity;active:modelData===Desk.player
                    onClicked:Desk.preferred=modelData.identity
                }
            }
        }
        Metrics {color:Desk.card}
        CalendarBox {}
        Section {visible:windows.count>0;text:Desk.tr("Открытые окна","Open windows")}
        Repeater {
            id:windows
            model:Wm.windows
            Rectangle {
                id:win
                required property var modelData
                width:parent.width;height:39;radius:11
                color:winHover.hovered || modelData.focused?Desk.subtle:Desk.card
                Txt {x:12;anchors.verticalCenter:parent.verticalCenter;color:Desk.accent;text:win.modelData.num||"·"}
                Txt {x:46;width:parent.width-65;anchors.verticalCenter:parent.verticalCenter;text:win.modelData.title}
                HoverHandler {id:winHover}
                TapHandler {
                    onTapped:{
                        Desk.dismiss()
                        Wm.perform("focus",win.modelData.id)
                    }
                }
            }
        }
    }
}
' > "$kyrina_stage/Dashboard.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import Quickshell
import "Logic.js" as Logic
Column {
    id:studio
    required property var monitor
    readonly property var sections:[
        Desk.tr("Оформление","Appearance"),Desk.tr("Панель","Panel"),Desk.tr("Док","Dock"),
        Desk.tr("Обои","Wallpaper"),Desk.tr("Виджеты","Widgets"),Desk.tr("Терминал","Terminal"),
        "Liquid Glass",Desk.tr("Сеанс","Session"),Desk.tr("Быстро","Quick setup"),Desk.tr("Все параметры","All settings"),"Fish",Desk.tr("Установка","Software")]
    readonly property var glyphs:["tune","panel","dock","wallpaper","grid","terminal","drop","bell","grid","search","fish","package"]
    readonly property var blocks:({clock:Desk.tr("Время","Time"),song:Desk.tr("Плеер","Player"),status:Desk.tr("Звук","Sound"),battery:Desk.tr("Батарея","Battery"),tray:Desk.tr("Трей","Tray")})
    readonly property var labels: ["Iris", "Ember", "Lagoon", "Sky", "Peony", "Lime", "Silver"]
    function findSetting(){Desk.catalog(-1,false);Qt.callLater(advanced.startSearch)}
    Shortcut {sequence:"Ctrl+F";enabled:studio.visible;onActivated:studio.findSetting()}
    Shortcut {sequence:"Ctrl+Z";enabled:studio.visible && Desk.canUndo;onActivated:Desk.undo()}
    Shortcut {sequence:"Ctrl+Shift+Z";enabled:studio.visible && Desk.canRedo;onActivated:Desk.redo()}
    spacing:17
    Row {
        id:top
        width:parent.width;spacing:6
        Image {width:24;height:24;fillMode:Image.PreserveAspectFit;
            source:Qt.resolvedUrl("kyrina-fastfetch.png");anchors.verticalCenter:parent.verticalCenter}
        Txt {
            text:"Kyrina    /    "+Desk.names[Desk.index]+"    ·    "+Wm.name
            width:Math.max(0,parent.width-247)
            font.weight:Font.DemiBold;font.pixelSize:19;height:36
        }
        Btn {text:Desk.english?"RU":"EN";onClicked:Desk.english=!Desk.english}
        Btn {glyph:"undo";enabled:Desk.canUndo;tip:Desk.tr("Отменить","Undo");onClicked:Desk.undo()}
        Btn {glyph:"redo";enabled:Desk.canRedo;tip:Desk.tr("Повторить","Redo");onClicked:Desk.redo()}
        Btn {glyph:"grid";tip:Desk.tr("Центр управления","Controls");onClicked:Desk.show("hub",studio.monitor)}
        Btn {glyph:"close";tip:Desk.tr("Закрыть","Close");onClicked:Desk.dismiss()}
    }
    Row {
        spacing:19; width:parent.width
        height:studio.height-top.height-studio.spacing
        Column {
            id:nav
            width:studio.width>660&&!Desk.p.compactNav?174:40;spacing:Math.max(1,Math.min(6,(studio.height-340)/10))
            Repeater {
                model:[8,9,0,6,1,2,3,4,5,10,7,11]
                Btn {
                    required property int index
                    required property int modelData
                    width:nav.width;height:Math.max(19,Math.min(43,(studio.height-58-11*nav.spacing)/12))
                    text:width>60?studio.sections[modelData]:""
                    tip:width>60?"":studio.sections[modelData]
                    glyph:studio.glyphs[modelData]
                    active:Desk.tab===modelData
                    onClicked:{if(modelData===9)Desk.catalog(-1,false);else Desk.tab=modelData;flick.contentY=0}
                }
            }
        }
        AllSettings {
            id:advanced
            visible:Desk.tab===9
            width:parent.width-nav.width-parent.spacing;height:parent.height
            groups:studio.sections
        }
        Flickable {
            id:flick
            visible:Desk.tab!==9
            width:parent.width-nav.width-parent.spacing;height:parent.height
            clip:true;contentHeight:sheet.implicitHeight+22
            Connections {target:Desk;function onTabChanged(){flick.contentY=0}}
            boundsBehavior:Flickable.StopAtBounds
            ScrollBar.vertical:ScrollBar{}
            Column {
                id:sheet
                width:flick.width-12;spacing:Desk.p.rowGap
                Row {
                    width:parent.width;spacing:8
                    Txt {
                        width:parent.width-(detailBtn.visible?detailBtn.width+8:0)
                        text:studio.sections[Desk.tab];font.pixelSize:23;font.weight:Font.DemiBold;height:38
                    }
                    Btn {
                        id:detailBtn;visible:Desk.tab<8 || Desk.tab===10;glyph:"tune";soft:true
                        text:Desk.tr("Детали","Details")
                        onClicked:Desk.catalog(Desk.tab,false)
                    }
                }
                QuickSetup {visible:Desk.tab===8;width:parent.width}
                Column {
                    width:parent.width;spacing:Desk.p.rowGap
                    visible:Desk.tab===0
                    Hint {text:Desk.tr("Выберите рабочий стол. Цвета, док и терминал сохраняются отдельно для каждого профиля.","Choose a desktop. Each profile remembers its colors, dock and terminal.")}
                    Row {
                        width:parent.width;spacing:9
                        Repeater {
                            model:Desk.names
                            Column {
                                id:preview
                                required property int index
                                required property string modelData
                                readonly property var preset:Desk.index===index?Desk.p:(Desk.saved[index]||Logic.defaults(index))
                                width:(parent.width-18)/3;spacing:7
                                Item {
                                    width:parent.width;height:Math.round(width*.65)
                                    Backdrop {
                                        anchors.fill:parent;small:true
                                        variant:preview.preset.wallpaper;file:preview.preset.photo
                                    }
                                    Rectangle {
                                        width:preview.preset.position===1?parent.width-12:7
                                        height:preview.preset.position===1?7:parent.height-12
                                        x:preview.preset.position===2?parent.width-13:6;y:6
                                        radius:4;color:preview.preset.light?"#f8f7ff":"#222034"
                                    }
                                    Rectangle {
                                        visible:preview.preset.dock
                                        width:preview.preset.dockEdge===1?8:parent.width*.55
                                        height:preview.preset.dockEdge===1?parent.height*.55:8
                                        x:preview.preset.dockEdge===1?(preview.preset.position===2?5:parent.width-13):(parent.width-width)/2
                                        y:preview.preset.dockEdge===1?(parent.height-height)/2:parent.height-14
                                        color:"#e51a1625";radius:4
                                    }
                                    Rectangle {anchors.fill:parent;color:"transparent";border.color:Desk.index===preview.index?Desk.accent:Desk.line;border.width:2}
                                }
                                Txt {
                                    width:parent.width
                                    color:Desk.index===preview.index?Desk.accent:Desk.fg
                                    text:(Desk.index===preview.index?"✓  ":"")+preview.modelData
                                    horizontalAlignment:Text.AlignHCenter
                                }
                                TapHandler {onTapped:Desk.choose(preview.index)}
                            }
                        }
                    }
                    Section {text:Desk.tr("Палитра","Palette")}
                    Flow {
                        width:parent.width;spacing:12
                        Repeater {
                            model:Desk.p.light?Desk.lightInks:Desk.inks
                            Rectangle {
                                id:swatch
                                required property int index
                                required property string modelData
                                width:34;height:34;radius:17;color:modelData
                                ToolTip.visible:swHover.hovered;ToolTip.text:studio.labels[index]
                                Glyph {anchors.centerIn:parent;visible:Desk.p.tint===swatch.index&&!Desk.p.autoTint&&!Desk.p.customAccent;glyph:"check";ink:Desk.ink}
                                HoverHandler {id:swHover}
                                TapHandler {onTapped:{Desk.apply({autoTint:false,customAccent:"",tint:swatch.index})}}
                            }
                        }
                    }
                    Row {
                        width:parent.width;spacing:8;visible:!Desk.p.autoTint
                        Rectangle {width:32;height:32;radius:10;color:Desk.accent}
                        TextField {
                            id:custom
                            width:115;height:34
                            text:Desk.p.customAccent||""
                            placeholderText:"#9c80ff"
                            color:Desk.fg
                            placeholderTextColor:Desk.mute
                            maximumLength:7
                            background:Rectangle {radius:8;color:Desk.card}
                            function apply(){
                                if(/^#?[a-fA-F0-9]{6}$/.test(text))Desk.set("customAccent",text.startsWith("#")?text:"#"+text)
                            }
                            onAccepted:apply()
                        }
                        Btn {glyph:"check";enabled:/^#?[a-fA-F0-9]{6}$/.test(custom.text);tip:Desk.tr("Применить цвет HEX","Apply HEX");onClicked:custom.apply()}
                    }
                    Flip {field:"autoTint";text:Desk.tr("Акцент из обоев","Accent from wallpaper")}
                    Flip {field:"light";text:Desk.tr("Светлая тема","Light theme")}
                    Range {field:"alpha";label:Desk.tr("Плотность фона панели и дока","Panel and dock opacity");lo:25}
                    Range {field:"radius";label:Desk.tr("Скругление","Corners");hi:42;unit:" px"}
                    Range {field:"border";label:Desk.tr("Контраст рамок","Outline intensity");hi:60}
                    Range {field:"motion";label:Desk.tr("Длительность анимаций","Motion duration");hi:500;unit:" ms";step:10}
                    Btn {
                        text:Desk.tr("Сбросить этот профиль","Reset this profile")
                        glyph:"reset";soft:true;onClicked:Desk.reset()
                    }
                }
                Column {
                    visible:Desk.tab===1;width:parent.width;spacing:Desk.p.rowGap
                    Choose {field:"position";title:Desk.tr("Расположение","Position");options:[Desk.tr("Слева","Left"),Desk.tr("Сверху","Top"),Desk.tr("Справа","Right")]}
                    Range {field:"size";label:Desk.tr("Толщина панели","Thickness");lo:42;hi:70;unit:" px"}
                    Range {field:"gap";label:Desk.tr("Отступ от экрана","Screen inset");hi:26;unit:" px"}
                    Range {field:"count";label:Desk.tr("Рабочие столы","Workspaces");lo:1;hi:12;unit:""}
                    Flip {field:"dots";text:Desk.tr("Точки вместо номеров","Workspace dots")}
                    Flip {field:"showWindows";text:Desk.tr("Кнопка обзора окон","Window overview button")}
                    Flip {field:"layout";visible:Wm.niri;text:Desk.tr("Переключатель раскладки Niri","Niri keyboard switcher")}
                    Flip {field:"windowTitle";visible:Desk.p.position===1;text:Desk.tr("Заголовок окна","Window title")}
                    Section {text:Desk.tr("Виджеты панели · порядок и видимость","Panel widgets · order and visibility")}
                    Hint {text:Desk.tr("Нажмите на модуль, чтобы включить или скрыть его. Стрелки меняют порядок. Настройки сохраняются в профиле. Батарея и плеер появляются при наличии источника.","Click a widget to show or hide it, use arrows to reorder. Changes are saved per profile; battery and media appear when available.")}
                    Repeater {
                        model:Desk.p.order
                        Row {
                            id:block
                            required property string modelData
                            required property int index
                            width:parent.width;spacing:4
                            Btn {
                                text:studio.blocks[block.modelData]
                                width:Math.max(85,parent.width-135)
                                property string setting: block.modelData==="battery"?"power":block.modelData==="status"?"stats":block.modelData==="song"?"music":block.modelData
                                active:Desk.p[setting]
                                glyph:active?"check":"add"
                                onClicked:Desk.set(setting,!active)
                            }
                            Btn {glyph:"up";enabled:block.index>0;onClicked:Desk.set("order",Logic.changeOrder(Desk.p.order,block.index,block.index-1))}
                            Btn {glyph:"down";enabled:block.index<4;onClicked:Desk.set("order",Logic.changeOrder(Desk.p.order,block.index,block.index+1))}
                        }
                    }
                }
                Column {
                    visible:Desk.tab===2;width:parent.width;spacing:Desk.p.rowGap
                    Flip {field:"dock";text:Desk.tr("Показывать док","Show dock")}
                    Choose {field:"dockEdge";options:[Desk.tr("Снизу","Bottom"),Desk.tr("Сбоку","Side")]}
                    Flip {field:"autoHide";text:Desk.tr("Скрывать до наведения на край","Reveal at screen edge")}
                    Flip {field:"reserve";visible:!Desk.p.autoHide;text:Desk.tr("Оставлять место под док","Reserve space for the dock")}
                    Flip {field:"names";text:Desk.tr("Подписи при наведении","Show tooltips")}
                    Range {field:"dockSize";label:Desk.tr("Размер значков","Icon size");lo:26;hi:72;unit:" px"}
                    Range {field:"dockSpace";label:Desk.tr("Расстояние между значками","Icon spacing");lo:4;hi:28;unit:" px"}
                    Range {field:"zoom";label:Desk.tr("Увеличение при наведении","Hover zoom");hi:60}
                    Section {text:Desk.tr("Открытые приложения","Running apps")}
                    Flip {field:"runningApps";text:Desk.tr("Показывать незакреплённые приложения","Show unpinned apps")}
                    Flip {field:"localDock";text:Desk.tr("Только окна этого монитора","Only windows on this display")}
                    Flip {field:"clickSwitch";text:Desk.tr("Щелчок переключает окна приложения","Click to cycle app windows")}
                    Range {visible:Desk.p.runningApps;field:"runningLimit";label:Desk.tr("Максимум новых значков","Maximum extra icons");lo:1;hi:10;unit:""}
                    Hint {text:Desk.tr("Средняя кнопка открывает новое окно. Правая закрепляет или убирает значок.","Middle-click for a new window. Right-click to pin or unpin.")}
                    Section {text:Desk.tr("Закреплено  ·  ","Pinned  ·  ")+Desk.p.pins.length+"/8"}
                    Repeater {
                        model:Desk.p.pins
                        Row {
                            id:pinned
                            required property string modelData
                            required property int index
                            width:parent.width
                            Txt {height:36;width:parent.width-115;text:Desk.apps.find(a=>a.id===pinned.modelData)?.name||pinned.modelData}
                            Btn {glyph:"up";enabled:pinned.index>0;onClicked:Desk.set("pins",Logic.changeOrder(Desk.p.pins,pinned.index,pinned.index-1))}
                            Btn {glyph:"down";enabled:pinned.index<Desk.p.pins.length-1;onClicked:Desk.set("pins",Logic.changeOrder(Desk.p.pins,pinned.index,pinned.index+1))}
                            Btn {glyph:"close";onClicked:Desk.set("pins",Desk.p.pins.filter(v=>v!==pinned.modelData))}
                        }
                    }
                    Btn {glyph:"pin";soft:true;text:Desk.tr("Закрепить из поиска","Pin from search");onClicked:Desk.show("apps",studio.monitor)}
                }
                Column {
                    visible:Desk.tab===3;width:parent.width;spacing:Desk.p.rowGap
                    Backdrop {width:parent.width;height:width*.43;small:true;visible:Desk.p.wallpaper!==4}
                    Flow {
                        width:parent.width;spacing:6
                        Repeater {
                            model:["Vesper","Sakura","Fjord",Desk.tr("Свои","Photos"),Desk.tr("Системные","External"),"Nacre","Coral"]
                            Btn {
                                required property int index
                                required property string modelData
                                text:modelData;active:index===Desk.p.wallpaper;soft:!active
                                onClicked:if(index===4)Desk.apply({wallpaper:index,autoTint:true});else Desk.set("wallpaper",index)
                            }
                        }
                    }
                    Range {visible:Desk.p.wallpaper!==4;field:"shade";label:Desk.tr("Затемнение","Dimming");hi:75}
                    Hint {
                        visible:Desk.p.wallpaper===4
                        text:Desk.externalWallpaper ?
                            Desk.tr("Акцент панели и дока автоматически берётся из внешних обоев.","Panel and dock colors automatically follow your external wallpaper.") :
                            Desk.tr("Путь к внешним обоям пока не найден. Поддерживаются swww, hyprpaper, swaybg и Waypaper.","Wallpaper path not detected yet. Supported: swww, hyprpaper, swaybg and Waypaper.")
                    }
                    Hint {
                        text:Desk.p.wallpaper===4?
                            Desk.tr("Режим для внешнего менеджера обоев. Если виджеты перекрыты, отключите их или используйте встроенный фон.","External wallpaper managers can cover desktop widgets."):
                            Desk.tr("Для своих фонов положите PNG, JPG или WebP в ~/Pictures/Wallpapers. Галерея обновляется автоматически.","Put PNG, JPG or WebP in ~/Pictures/Wallpapers. The gallery refreshes automatically.")
                    }
                    Btn {glyph:"folder";text:Desk.tr("Открыть папку","Open folder");soft:true;onClicked:Quickshell.execDetached(["xdg-open",Quickshell.env("HOME")+"/Pictures/Wallpapers"])}
                    Grid {
                        width:parent.width;columns:3;spacing:8;visible:Desk.p.wallpaper===3
                        Repeater {
                            model:Desk.p.wallpaper===3?Desk.photos:[]
                            Rectangle {
                                id:photo
                                required property string modelData
                                width:(parent.width-16)/3;height:width*.56;clip:true
                                color:Desk.card
                                Image {
                                    anchors.fill:parent;anchors.margins:3
                                    source:photo.modelData;asynchronous:true
                                    sourceSize.width:300;fillMode:Image.PreserveAspectCrop
                                }
                                border.width:2;border.color:Desk.p.photo===modelData?Desk.accent:"transparent"
                                TapHandler {onTapped:Desk.set("photo",photo.modelData)}
                            }
                        }
                    }
                }
                Column {
                    width:parent.width;spacing:Desk.p.rowGap;visible:Desk.tab===4
                    Flip {field:"widget";text:Desk.tr("Часы на рабочем столе","Desktop clock")}
                    Flip {field:"twelve";text:Desk.tr("12-часовой формат","12-hour clock")}
                    Flip {field:"track";text:Desk.tr("Обложка и управление музыкой","Media controls")}
                    Flip {field:"resources";text:Desk.tr("График процессора и память","CPU graph and memory")}
                    Choose {field:"widgetPlace";title:Desk.tr("Положение виджетов","Widget placement");options:[Desk.tr("Слева","Left"),Desk.tr("По центру","Center"),Desk.tr("Справа","Right")]}
                    Range {field:"clockSize";label:Desk.tr("Размер часов","Clock size");lo:48;hi:146;unit:" px"}
                    Range {field:"clockOpacity";label:Desk.tr("Непрозрачность часов","Clock opacity");lo:30}
                }
                Column {
                    width:parent.width;spacing:Desk.p.rowGap;visible:Desk.tab===5
                    TerminalPreview {width:parent.width}
                    Row {
                        spacing:8
                        Btn {glyph:"terminal";active:true;text:Desk.tr("Проверить в Kitty","Try in Kitty");onClicked:Desk.terminal()}
                        Btn {glyph:"reset";soft:true;text:Desk.tr("По умолчанию","Reset terminal");onClicked:Desk.resetTerminal()}
                    }
                    Hint {text:Desk.tr("Предпросмотр примерный. Новые окна используют выбранные параметры. Размером плиточных окон управляет композитор.","Approximate preview. Settings apply to new windows. The compositor sizes tiled windows.")}
                    Choose {field:"termColor";options:["Iris","Ember","Lagoon","Paper","Carbon"]}
                    Flip {field:"termAccent";text:Desk.tr("Цвет курсора из темы оболочки","Use shell accent for cursor")}
                    Flip {field:"termBlur";text:Desk.tr("Размытие фона Kitty при прозрачности","Blur behind transparent Kitty windows")}
                    Choose {title:Desk.tr("Шрифт","Font");field:"fontFamily";options:["Mono","JetBrains Mono","Fira Code","Iosevka"]}
                    Range {field:"font";label:Desk.tr("Размер текста","Text size");lo:9;hi:26;unit:" pt"}
                    Range {field:"termClear";label:Desk.tr("Прозрачность","Transparency");hi:65}
                    Flip {field:"splitPad";text:Desk.tr("Раздельные отступы","Independent padding")}
                    Repeater {
                        model:Desk.p.splitPad?["padTop","padRight","padBottom","padLeft"]:[]
                        TuningControl {required property string modelData;descriptor:Desk.specs[modelData]}
                    }
                    Range {visible:!Desk.p.splitPad;field:"padding";label:Desk.tr("Отступы","Padding");hi:30;unit:" pt"}
                    Range {field:"termLine";label:Desk.tr("Дополнительный интервал строк","Extra line spacing");hi:12;unit:" px"}
                    Flip {field:"ligatures";text:Desk.tr("Лигатуры шрифта","Font ligatures")}
                    Section {text:Desk.tr("Размер и история","Size and history")}
                    Range {field:"termCols";label:Desk.tr("Столбцы","Columns");lo:60;hi:200;unit:""}
                    Range {field:"termRows";label:Desk.tr("Строки","Rows");lo:16;hi:70;unit:""}
                    Range {field:"scrollback";label:Desk.tr("История вывода","Scrollback lines");lo:1000;hi:50000;step:1000;unit:""}
                    Choose {title:Desk.tr("Курсор","Cursor");field:"cursor";options:[Desk.tr("Блок","Block"),Desk.tr("Черта","Beam"),Desk.tr("Линия","Underline")]}
                    Flip {field:"blink";text:Desk.tr("Мигающий курсор","Blinking cursor")}
                    Flip {field:"trail";text:Desk.tr("Анимированный след курсора","Cursor trail")}
                    Flip {field:"termBell";text:Desk.tr("Звуковой сигнал","Audio bell")}
                    Choose {field:"tabs";title:Desk.tr("Вкладки","Tabs");options:["Fade","Powerline","Line",Desk.tr("Скрыть","Hidden")]}
                    Btn {text:Desk.tr("Настроить Fish","Configure Fish");glyph:"fish";soft:true;onClicked:Desk.tab=10}
                    Hint {text:Desk.tr("Изменения применятся в новом окне Kitty из Kyrina. Дополнительные шрифты должны быть установлены.","Changes apply to new Kitty windows launched by Kyrina. Extra fonts must be installed.")}
                    Btn {glyph:"terminal";active:true;text:Desk.tr("Открыть терминал","Open terminal");onClicked:Desk.terminal()}
                }
                Software {
                    visible:Desk.tab===11;width:parent.width
                    onReviewChanged:if(review)flick.contentY=0
                }
                FishSetup {visible:Desk.tab===10;width:parent.width}
                GlassSettings {visible:Desk.tab===6;width:parent.width}
                SessionSettings {visible:Desk.tab===7;width:parent.width}
            }
        }
    }
}
' > "$kyrina_stage/Studio.qml"; or exit 1
printf '%s' 'import QtQuick
import "Logic.js" as Logic
Item {
    id:term
    readonly property real upper:Desk.p.splitPad?Desk.p.padTop:Desk.p.padding
    readonly property real lower:Desk.p.splitPad?Desk.p.padBottom:Desk.p.padding
    readonly property bool multiline:Desk.p.fishWrap && Desk.p.promptStyle>0
    height:Math.max(186,106+(upper+lower)*1.33+Desk.p.font*(multiline?5:3.6))
    clip:true
    readonly property var theme:Logic.terminalTheme(Desk.p,Desk.accent.toString())
    readonly property string family:["monospace","JetBrains Mono","Fira Code","Iosevka"][Desk.p.fontFamily]
    readonly property string cwd:["~","~","user@arch ~","~/kyrina (main)"][Desk.p.promptStyle]
    readonly property string prefix:!Desk.p.promptStyle?"~> ":(multiline?"":cwd+" ")+Logic.fishSymbol(Desk.p)+" "
    readonly property color promptInk:[theme[2],"#74cc82","#ecbe60","#da8add",theme[1]][Desk.p.fishColor]
    Backdrop {anchors.fill:parent;small:true}
    Rectangle {anchors.fill:parent;color:term.theme[0];opacity:1-Desk.p.termClear/100}
    Rectangle {
        anchors.left:parent.left;anchors.right:parent.right;height:34;color:"#1c9292ba"
        Row {
            x:14;spacing:6;anchors.verticalCenter:parent.verticalCenter
            Repeater {model:["#ff857f","#ffd875","#64dba0"];Rectangle {required property string modelData;width:10;height:10;radius:5;color:modelData}}
        }
        Txt {
            anchors.centerIn:parent;color:term.theme[1]
            text:"fish    ·    "+Desk.p.termCols+" × "+Desk.p.termRows
            font.pixelSize:12
        }
    }
    Column {
        x:10+(Desk.p.splitPad?Desk.p.padLeft:Desk.p.padding)*1.33;y:44+term.upper*1.33
        spacing:Desk.p.termLine+3;width:parent.width-x-10-(Desk.p.splitPad?Desk.p.padRight:Desk.p.padding)*1.33;clip:true
        Text {color:term.theme[1];font:prompt.font;text:"kyrina  /  "+Wm.name+"  /  arch";opacity:.78}
        Text {visible:term.multiline;color:term.promptInk;font:prompt.font;text:term.cwd}
        Row {
            Text {id:prompt;color:term.promptInk;font.pointSize:Desk.p.font;font.family:term.family;text:term.prefix}
            Text {text:"ls";color:term.theme[1];font:prompt.font}
            Rectangle {
                id:caret;color:term.theme[2];width:Desk.p.cursor===1?Desk.p.beamSize*1.333:Desk.p.font*.78;height:Desk.p.cursor===2?Desk.p.underlineSize*1.333:prompt.height;y:prompt.height-height
                SequentialAnimation on opacity {
                    running:term.visible && Desk.p.blink;loops:Animation.Infinite
                    NumberAnimation{to:0.24;duration:Desk.p.blinkSpeed*1000}
                    NumberAnimation{to:1;duration:Desk.p.blinkSpeed*1000}
                    onRunningChanged:if(!running)caret.opacity=1
                }
            }
            Text {text:Desk.p.hints?" -la":"";font:prompt.font;color:[term.theme[1],"#959595","#8498fa","#66c6dc"][Desk.p.fishSuggestColor];opacity:.58}
        }
    }
    Text {
        visible:Desk.p.clockPrompt;anchors.right:parent.right;anchors.rightMargin:14;anchors.bottom:parent.bottom;anchors.bottomMargin:12
        font.family:term.family;color:term.theme[1];opacity:.68;text:Desk.hhmm
    }
}
' > "$kyrina_stage/TerminalPreview.qml"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/Overlay.qml"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import Quickshell

ShellRoot {
    Component.onCompleted: { console.log("Kyrina 0.5 · "+Wm.name+" · "+Desk.names[Desk.index]) }
    Variants {
        model:Quickshell.screens
        delegate:Scope {
            id:output
            required property var modelData
            Desktop {screen:output.modelData}
            Bar {screen:output.modelData}
            Dock {screen:output.modelData}
            Overlay {screen:output.modelData}
            Toast {screen:output.modelData}
        }
    }
}
' > "$kyrina_stage/shell.qml"; or exit 1
printf '%s' '# Kyrina Shell 0.5.2 · Pearl / Orbit / Focus

Русский · English below

Оболочка для уже запущенного сеанса Niri или Hyprland в Arch Linux. Нужны Quickshell 0.3.2 или новее, Qt 6 с SVG, Python, Kitty и Fish. Для компиляции шейдера нужен qt6-shadertools. Для работы сети и Bluetooth используются nmcli и bluetoothctl, для яркости brightnessctl. Если устройство или программа не найдены, соответствующий элемент скрывается. Звук и микрофон используют PipeWire, управление проигрывателями использует MPRIS.

## Установка и запуск

В обновлённой системе выполните

    sudo pacman -S --needed quickshell qt6-svg qt6-shadertools python kitty fish ttf-inter papirus-icon-theme
    fish kyrina-0.5.2.fish --check
    fish kyrina-0.5.2.fish --try

Остановите пробную версию через Ctrl+C. На время проверки приостановите другие панели и предыдущую Kyrina. Пробный режим использует временную папку с программой, но сохраняет выбранные настройки через Qt. Установщик не переписывает конфиги композиторов, Fish и Kitty. Для постоянной установки в отдельный каталог выполните

    fish kyrina-0.5.2.fish --install
    qs -c kyrina-052

Повторная установка не перезаписывает существующий каталог. Остановка через Ctrl+C. Автозапуск при желании добавляется вручную. Для Niri на верхнем уровне config.kdl подойдёт следующая строка

    spawn-at-startup "qs" "-c" "kyrina-05"

Для исходников выполните fish kyrina-0.5.2.fish --extract. В каталоге kyrina-0.5 можно запустить fish bake.fish, затем qs -p "$PWD/shell.qml". Тесты логики запускаются командой node tests.cjs при наличии Node.js и Fish. Режим --check не создаёт постоянного каталога, проверяет синтаксис QML при наличии qmlformat, Python, сборку шейдера и доступность окружения. Проверка не запускает Wayland.

## Быстрые и точные настройки

Правая кнопка по значку управления открывает персонализацию. «Быстро» меняет размер сразу 11 параметров. Размеры от XS до XL действуют только на текущий профиль. Ползунок масштаба меняет размер элементов внутри окон Kyrina. На небольшом экране масштаб ограничивается доступным местом. Размер окон остальных программ не меняется.

Ctrl+F открывает поиск по 158 настройкам. Поиск понимает русское и английское названия. Отметьте часто используемые значения звёздочкой. Звёзды общие, значения раздельные. Вводите дроби с запятой или точкой. Enter подтверждает число. Esc отменяет ввод. Кнопки «−» и «+» меняют значение на один шаг. Стрелка рядом со звездой сбрасывает параметр. Ctrl+Z и Ctrl+Shift+Z отменяют или возвращают изменения. История до 40 шагов очищается при смене профиля.

При первом запуске версия 0.5 пробует скопировать настройки 0.4 из категории kyrina/v4, если они доступны тому же приложению Qt. Старая сборка остаётся в своей папке. Новое имя конфигурации для запуска и IPC — kyrina-05.

В разделе Fish можно выбрать клавиши Emacs, Vi или гибридный режим, настроить вид пути и приглашение, Git, подсказки, часы и работу с историей. Для собственного приглашения из config.fish выберите вариант Fish. Закрытый режим запускает Fish с --private для истории текущего сеанса. Для шрифта, прозрачности, вкладок и курсора откройте раздел «Терминал». Настройки действуют на окна, которые открыты через Kyrina после изменения.

## Установка приложений и драйверов

Откройте «Установка». Локальная проверка читает /sys, /proc и списки пакетов pacman. Выберите пакеты, нажмите «К установке» и проверьте команду. В Fish проверьте зависимости, замены и запрос pacman. Пароль sudo вводится в терминале. Если передумали, нажмите Ctrl+C до начала транзакции. Не прерывайте уже начатую установку.

- Каталог использует репозитории core и extra в Arch Linux. Поиск фильтрует только встроенный список. В нём 32 пункта. Установка использует pacman -S --needed. Полное обновление -Syu можно выбрать явно. Не обновляйте базу отдельно от системы. При устаревшей базе или несовпадении версий сначала выполните полное обновление и прочитайте объявления Arch.
- Производитель устройства не гарантирует совместимость пакета. Для NVIDIA Open необходимы Turing или новее и подходящее ядро linux или linux-lts. При установленном NVIDIA DKMS или нестандартном ядре кнопка недоступна. Старые карты требуют отдельной проверки. Учитывайте сторонние драйверы, загрузчик и Secure Boot. Установка пакета микрокода не проверяет параметры загрузчика.
- После установки оборудования проверьте, нужны ли перезагрузка, настройка загрузчика или включение службы. Система не перезагружается автоматически. Службы не включаются, пароли не читаются, AUR не используется. После завершения закройте окно Fish и проверьте статус в каталоге.
- Если графическая сессия не запускается, сначала настройте базовый видеодрайвер средствами Arch. Этот каталог доступен внутри уже работающей сессии Wayland.

## Управление

- Звезда открывает поиск по приложениям. Стрелки и Enter запускают приложение, значок булавки закрепляет его в доке.
- Значок окна открывает обзор. Поиск фильтрует окна по имени, приложению или выходу. Щелчок по столу фильтрует окна, повторный переключает стол. Чтобы перенести окно, нажмите значок монитора на карточке и выберите стол. Кнопка обзора Niri открывает нативную сетку. Правая кнопка на значке окон панели также открывает обзор Niri.
- Док показывает закреплённые и открытые приложения. Левый щелчок переключает окна одной группы. Средний запускает новый экземпляр, если есть запись приложения. Правый закрепляет или снимает закрепление. Принадлежность к группе определяется по app_id и идентификатору desktop-файла.
- Ползунки в углу панели открывают центр управления. Правая кнопка открывает настройки. Для выхода нажмите Esc или щёлкните снаружи.
- В сеансе можно включить приём уведомлений, если не используется другой демон. Список живёт в памяти. Для фокуса выберите продолжительность работы и перерыва. Значок часов в центре управления меняет режим. При завершении появляется баннер, следующий интервал запускается вручную.
- Профили автономны. Qt Settings сохраняет значения в категории kyrina/v5. Язык и включение сервиса уведомлений общие. Каждый профиль запоминает цвета, позицию панели, док, виджеты и терминал. Сброс профиля можно отменить до переключения.
- Свои JPG, PNG, WebP добавляйте в ~/Pictures/Wallpapers. В режиме внешних обоев преломление недоступно. В разделе Liquid Glass можно менять блик, преломление, скругление, прозрачность, затемнение и запрос размытия. Преломление использует изображение обоев Kyrina, без захвата окон. Для размытия используется протокол ext-background-effect-v1. Niri поддерживает его с 26.04. Если композитор не поддерживает протокол, остаются прозрачность и оформление кромок. В Niri по умолчанию может размываться только фон рабочего стола.
- В разделе Терминал выберите шрифт, отступы, курсор, прозрачность, размытие, оформление вкладок и Fish. Проверьте новое окно кнопкой запуска. Шрифты JetBrains Mono, Fira Code и Iosevka требуют отдельной установки. Встроенный предпросмотр приблизительный. Размер плиточного окна задаёт композитор. Для новых вкладок Kitty получает тот же профиль Fish, с которым запущено окно. Личные конфиги не изменяются.

## Горячие клавиши

Установленная сборка принимает команды из терминала. Их можно назначить свободным сочетаниям клавиш в композиторе.

    qs -c kyrina-052 ipc call kyrina quick
    qs -c kyrina-052 ipc call kyrina fine
    qs -c kyrina-052 ipc call kyrina software
    qs -c kyrina-052 ipc call kyrina launcher
    qs -c kyrina-052 ipc call kyrina windows
    qs -c kyrina-052 ipc call kyrina overview
    qs -c kyrina-052 ipc call kyrina dashboard
    qs -c kyrina-052 ipc call kyrina settings
    qs -c kyrina-052 ipc call kyrina fish
    qs -c kyrina-052 ipc call kyrina terminal
    qs -c kyrina-052 ipc call kyrina timer
    qs -c kyrina-052 ipc call kyrina quiet
    qs -c kyrina-052 ipc call kyrina profile 2
    qs -c kyrina-052 ipc call kyrina close

## Проверка на компьютере

1. На двух мониторах проверьте разные активные столы. Смените стол колесом и переключите окно из обзора. На Niri также протестируйте плавающий режим и возврат из полноэкранного режима.
2. Поменяйте цвета и настройки Fish. Откройте терминал, смените профиль и вернитесь. Перезапустите оболочку и проверьте, что выбранный профиль сохранился.
3. Сравните прозрачность с включённым и отключённым размытием. Остановите другие сервисы уведомлений перед проверкой приёма.
4. Чтобы убрать сборку, остановите процесс, уберите добавленный вручную автозапуск и переместите только каталог kyrina-05 из каталога quickshell в XDG_CONFIG_HOME. Не удаляйте остальные конфиги.

## English

Kyrina is a desktop shell for an existing Niri or Hyprland session on Arch Linux. Install the packages above. Use --check for diagnostics, --try for a temporary launch and --install to install alongside older versions. Run qs -c kyrina-052. Stop with Ctrl+C. Use --extract for the complete source. Run fish bake.fish in the source directory before launching directly to enable the optional lens shader. The installer leaves your compositor, Kitty and Fish configurations unchanged. It adds no automatic startup rules.

Click the star to search apps. Pin apps with the pin button. Click a running dock app to cycle its windows, middle-click to launch again, right-click to pin or unpin. Open Windows to filter by display, title or app. Click a workspace twice to switch, or use the monitor icon on a window to move it. Right-click the panel controls to open Settings. Select EN to change language. Three separate profiles store appearance and terminal preferences. Place wallpapers in ~/Pictures/Wallpapers. The glass edge shader samples Kyrina wallpaper only. Native blur requires compositor support for ext-background-effect, available in Niri since 26.04. Compositor policies affect the result.

Open Terminal to adjust Kitty and Fish for new Kyrina windows. Tiled window size is controlled by the compositor. New tabs use the Fish startup profile passed when the window launched. In Session, enable notification reception only if no other notification daemon is running. Timers, the launcher, settings, terminal and window overview are also accessible via the IPC calls above. To remove, stop the process and move only the installed kyrina-052 folder out of the Quickshell config directory.

Quick setup applies one of five size presets to the current profile. Ctrl+F searches 158 controls. Star to favorite a setting, type a number to edit it precisely and use Ctrl+Z to undo. Fish controls include editing keys, prompt, path, suggestions, Git and private history. The Software tab checks installed packages and local PCI vendor IDs. Review all packages before continuing in Fish. Only core/extra packages are offered. A full system upgrade is optional. Verify GPU generation, kernel and firmware requirements. NVIDIA Open requires Turing or newer. Service activation, boot configuration and reboots are manual.

https://man.archlinux.org/man/pacman.8.en
https://archlinux.org/news/nvidia-590-driver-drops-pascal-support-main-packages-switch-to-open-kernel-modules/
https://fishshell.com/docs/current/cmds/fish.html

This is a preview build. Test it on your compositor before enabling any autostart.
https://quickshell.org/docs/v0.3.2/types/Quickshell.Wayland/BackgroundEffect/
https://niri-wm.github.io/niri/Window-Effects.html
https://docs.rs/niri-ipc/latest/niri_ipc/
https://sw.kovidgoyal.net/kitty/conf/
## Kyrina Fastfetch (0.5.2)

The --all mode installs core Arch packages (with pacman confirmations) and then installs Kyrina.
Automatic Fish greeting is added as an independent conf.d file without rewriting existing config.fish.
The Kitty image logo uses kitty-direct; other terminals fall back to the colorful ASCII mark.
Run kyrina-fetch inside Fish. Disable the autostart with set -Ux KYRINA_NO_FASTFETCH 1.
The installer never overwrites an existing ~/.config/fastfetch/config.jsonc.
Hardware-specific GPU drivers still require individual confirmation in the Software tab.

SPDX-License-Identifier: GPL-3.0-only
' > "$kyrina_stage/README.md"; or exit 1
printf '%s' 'Kyrina Shell
SPDX-License-Identifier: GPL-3.0-only

This program is free software. You may redistribute it and modify it under
the terms of version 3 of the GNU General Public License as published by the
Free Software Foundation. This program is provided without any warranty.

Full license text: https://www.gnu.org/licenses/gpl-3.0.txt
On Arch Linux, see /usr/share/licenses/spdx/GPL-3.0-only.txt when installed.
' > "$kyrina_stage/LICENSE"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
// Niri IPC v1. Workspace ids are global, while indices are local to an output.
function empty(){return {spaces:[],windows:[],layouts:[],layout:0,overview:false}}
function reduce(s,e){
    const w=s.windows, a=s.spaces
    function patch(p){return Object.assign({},s,p)}
    function edit(list,fn){return list.map(v=>Object.assign({},v,fn(v)))}
    if(e.WorkspacesChanged)return patch({spaces:e.WorkspacesChanged.workspaces})
    if(e.WindowsChanged)return patch({windows:e.WindowsChanged.windows})
    if(e.WindowOpenedOrChanged){
        const v=e.WindowOpenedOrChanged.window
        const next=w.filter(x=>x.id!==v.id)
        if(v.is_focused) return patch({windows:edit(next,x=>({is_focused:false})).concat([v])})
        return patch({windows:next.concat([v])})
    }
    if(e.WindowClosed)return patch({windows:w.filter(x=>x.id!==e.WindowClosed.id)})
    if(e.WindowFocusChanged)return patch({windows:edit(w,v=>({is_focused:v.id===e.WindowFocusChanged.id}))})
    if(e.WindowUrgencyChanged){
        const u=e.WindowUrgencyChanged
        return patch({windows:edit(w,v=>v.id===u.id?{is_urgent:u.urgent}:{})})
    }
    if(e.WorkspaceUrgencyChanged){
        const u=e.WorkspaceUrgencyChanged
        return patch({spaces:edit(a,v=>v.id===u.id?{is_urgent:u.urgent}:{})})
    }
    if(e.WorkspaceActivated){
        const m=e.WorkspaceActivated, dest=a.find(x=>x.id===m.id)
        if(!dest)return s
        return patch({spaces:edit(a,v=>({
            is_active:v.output===dest.output?v.id===m.id:v.is_active,
            is_focused:m.focused?v.id===m.id:v.is_focused
        }))})
    }
    if(e.WorkspaceActiveWindowChanged){
        const c=e.WorkspaceActiveWindowChanged
        return patch({spaces:edit(a,v=>v.id===c.workspace_id?{active_window_id:c.active_window_id}:{})})
    }
    if(e.KeyboardLayoutsChanged){
        const k=e.KeyboardLayoutsChanged.keyboard_layouts
        return patch({layouts:k.names,layout:k.current_idx})
    }
    if(e.KeyboardLayoutSwitched)return patch({layout:e.KeyboardLayoutSwitched.idx})
    if(e.OverviewOpenedOrClosed)return patch({overview:e.OverviewOpenedOrClosed.is_open})
    return s
}
function workspaceMap(s) {
    return s.spaces.map(v=>({id:v.id,num:v.idx,name:v.name||"",output:v.output||"",
        active:v.is_active,focused:v.is_focused,urgent:!!v.is_urgent,
        used:s.windows.some(w=>w.workspace_id===v.id),last:v.active_window_id}))
}
function windowMap(s){
    return s.windows.map(v=>{
        const d=s.spaces.find(x=>x.id===v.workspace_id)
        return {id:v.id,title:v.title||v.app_id||"—",app:v.app_id||"",focused:!!v.is_focused,
            urgent:!!v.is_urgent,workspace:v.workspace_id,output:d?.output||"",num:d?.idx||0,
            floating:!!v.is_floating}
    }).sort((a,b)=>a.id-b.id)
}
function request(kind,id,target){
    const valid=n=>Number.isSafeInteger(n)&&n>=0
    let command
    if(kind==="overview")command={ToggleOverview:{}}
    else if(kind==="layout")command={SwitchLayout:{layout:"Next"}}
    else if(!valid(id))return ""
    else if(kind==="workspace")command={FocusWorkspace:{reference:{Id:id},skip_animation:false}}
    else if(kind==="focus")command={FocusWindow:{id:id}}
    else if(kind==="move" && valid(target))command={MoveWindowToWorkspace:{window_id:id,reference:{Id:target},focus:false}}
    else if(kind==="floating")command={ToggleWindowFloating:{id:id}}
    else if(kind==="full")command={FullscreenWindow:{id:id}}
    else return ""
    return JSON.stringify({Action:command})+"\n"
}
' > "$kyrina_stage/Niri.js"; or exit 1
printf '%s' 'pragma Singleton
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
                write(\'"EventStream"\\n\')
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
        const key=String(appId||"").trim().toLowerCase().replace(/\\.desktop$/,"")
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
' > "$kyrina_stage/Wm.qml"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/HyprBridge.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import Quickshell
Item {
    id: atlas
    required property var monitor
    property var selected:null
    property var moveId:null
    readonly property var spaces:Wm.spaces.slice().sort((a,b)=>a.output.localeCompare(b.output)||a.num-b.num)
    readonly property var results:{
        const q=find.text.trim().toLowerCase()
        return Wm.windows.filter(v=>(selected===null||selected===v.workspace)
            && (v.title+" "+v.app+" "+v.output).toLowerCase().includes(q))
    }
    function reset(){
        selected=null;moveId=null;find.clear()
        grid.currentIndex=0
        find.forceActiveFocus()
    }
    function choose(win){
        if(!win)return
        Desk.dismiss()
        Wm.perform("focus",win.id)
    }
    function pick(space){
        if(moveId!==null){
            Wm.perform("move",moveId,space.id)
            moveId=null
            selected=space.id
        }else if(selected===space.id){
            Desk.dismiss()
            Wm.perform("workspace",space.id)
        }else selected=space.id
    }
    onSpacesChanged:if(selected!==null&&!spaces.some(s=>s.id===selected))selected=null
    Column {
        anchors.fill:parent;spacing:13
        Row {
            width:parent.width;spacing:6
            Txt {
                width:parent.width-48-(overview.visible?overview.width+6:0)
                height:36;text:Desk.tr("Окна","Windows")+"   /   "+Wm.name
                font.pixelSize:23;font.weight:Font.DemiBold
            }
            Btn {
                id:overview;visible:Wm.niri;glyph:"grid";soft:true
                text:Desk.tr("Обзор Niri","Niri overview")
                onClicked:{Desk.dismiss();Wm.perform("overview")}
            }
            Btn {glyph:"close";onClicked:Desk.dismiss()}
        }
        Rectangle {
            width:parent.width;height:46;radius:15;color:Desk.card
            Glyph {x:16;anchors.verticalCenter:parent.verticalCenter;glyph:"search";ink:Desk.accent}
            TextField {
                id:find;anchors.fill:parent;anchors.leftMargin:42;anchors.rightMargin:14
                font.pixelSize:16;placeholderTextColor:Desk.mute;color:Desk.fg;background:null
                placeholderText:Desk.tr("Найти окно, приложение или монитор","Find window, app or display")
                onTextChanged:grid.currentIndex=0
                Keys.onDownPressed:grid.moveCurrentIndexDown()
                Keys.onUpPressed:grid.moveCurrentIndexUp()
                Keys.onReturnPressed:atlas.choose(atlas.results[Math.max(0,grid.currentIndex)])
                Keys.onEnterPressed:atlas.choose(atlas.results[Math.max(0,grid.currentIndex)])
                Keys.onEscapePressed:{if(atlas.moveId!==null)atlas.moveId=null;else Desk.dismiss()}
            }
        }
        ListView {
            id:desks
            orientation:ListView.Horizontal;spacing:8
            clip:true;width:parent.width;height:89
            boundsBehavior:Flickable.StopAtBounds
            ScrollBar.horizontal:ScrollBar{}
            model:atlas.spaces
            header:Item {
                width:89;height:77
                Btn {
                    width:81;height:76;soft:true;active:atlas.selected===null&&atlas.moveId===null
                    text:atlas.moveId===null?Desk.tr("Все","All"):Desk.tr("Отмена","Cancel")
                    onClicked:{atlas.selected=null;atlas.moveId=null}
                }
            }
            delegate:Rectangle {
                id:space
                required property var modelData
                readonly property bool chosen:atlas.selected===modelData.id
                readonly property var opened:Wm.windows.filter(v=>v.workspace===modelData.id)
                width:128;height:76;radius:16
                color:chosen?Desk.accent:hot.hovered?Desk.subtle:Desk.card
                border.color:modelData.active?Desk.accent:Desk.line
                Txt {
                    x:12;y:10;width:104;font.pixelSize:12
                    text:(space.modelData.name||space.modelData.num)+"   "+space.modelData.output
                    color:space.chosen?Desk.ink:Desk.fg
                }
                Row {
                    x:12;y:36;spacing:5
                    Repeater {
                        model:space.opened.slice(0,4)
                        Image {
                            required property var modelData
                            width:21;height:21;sourceSize.width:42;sourceSize.height:42
                            source:Desk.windowIcon(modelData.app)
                        }
                    }
                    Txt {visible:!space.opened.length;color:space.chosen?Desk.ink:Desk.mute;font.pixelSize:12;text:Desk.tr("Свободно","Empty")}
                }
                HoverHandler {id:hot}
                TapHandler {onTapped:atlas.pick(space.modelData)}
                TapHandler {acceptedButtons:Qt.RightButton;onTapped:{Desk.dismiss();Wm.perform("workspace",space.modelData.id)}}
            }
        }
        Hint {
            text:Wm.issue || (atlas.moveId!==null?Desk.tr("Выберите стол для переноса. Esc отменит выбор.","Select a destination. Esc cancels the move."):
                Desk.tr("Стол фильтрует окна. Повторный щелчок открывает стол.","Select a workspace to filter. Click again to switch."))
        }
        GridView {
            id:grid
            width:parent.width;height:Math.max(56,atlas.height-y)
            clip:true;cellWidth:Math.floor(width/(width>=630?2:1));cellHeight:129
            boundsBehavior:Flickable.StopAtBounds
            ScrollBar.vertical:ScrollBar{}
            model:atlas.results
            keyNavigationWraps:true
            Txt {anchors.centerIn:parent;visible:!grid.count;color:Desk.mute;text:Desk.tr("Здесь нет окон","No windows here")}
            delegate:Item {
                id:slotItem
                required property var modelData
                required property int index
                width:grid.cellWidth;height:grid.cellHeight
                Rectangle {
                    anchors.fill:parent;anchors.rightMargin:10;anchors.bottomMargin:10
                    radius:Math.min(20,Desk.p.radius)
                    color:over.hovered||slotItem.GridView.isCurrentItem?Desk.subtle:Desk.card
                    border.color:slotItem.modelData.focused?Desk.accent:Desk.line
                    Item {
                        anchors.fill:parent;anchors.bottomMargin:46
                        Image {
                            x:15;y:14;width:42;height:42;sourceSize.width:84;sourceSize.height:84
                            source:Desk.windowIcon(slotItem.modelData.app)
                        }
                        Column {
                            x:71;y:14;width:parent.width-x-14;spacing:5
                            Txt {width:parent.width;text:slotItem.modelData.title;font.pixelSize:15;font.weight:Font.DemiBold}
                            Txt {width:parent.width;text:slotItem.modelData.app+"   ·   "+slotItem.modelData.output+" / "+slotItem.modelData.num;color:Desk.mute;font.pixelSize:12}
                        }
                        HoverHandler {id:over}
                        TapHandler {onTapped:atlas.choose(slotItem.modelData)}
                    }
                    Row {
                        x:11;y:72;spacing:6
                        Btn {glyph:"right";text:Desk.tr("Открыть","Focus");active:Boolean(slotItem.modelData.focused ?? false);onClicked:atlas.choose(slotItem.modelData)}
                        Btn {
                            glyph:"display";soft:true;active:atlas.moveId===slotItem.modelData.id
                            tip:Desk.tr("Перенести на стол","Move to workspace")
                            onClicked:atlas.moveId=active?null:slotItem.modelData.id
                        }
                        Btn {
                            visible:!!Wm.niri;glyph:"window";active:Boolean(slotItem.modelData.floating ?? false)
                            tip:Desk.tr("Плавающее окно","Toggle floating");onClicked:Wm.perform("floating",slotItem.modelData.id)
                        }
                        Btn {
                            visible:!!Wm.niri;glyph:"expand";tip:Desk.tr("На весь экран","Fullscreen")
                            onClicked:{Desk.dismiss();Wm.perform("full",slotItem.modelData.id)}
                        }
                    }
                }
            }
        }
    }
}
' > "$kyrina_stage/Atlas.qml"; or exit 1
printf '%s' '#version 440
// SPDX-License-Identifier: GPL-3.0-only
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 bounds;
    vec2 pointerPt;
    vec4 region;
    vec4 finish;
    vec4 detail;
    float picture;
} ubuf;
layout(binding=1) uniform sampler2D source;
void main() {
    vec2 uv=qt_TexCoord0;
    vec2 span=max(ubuf.bounds,vec2(1.0));
    vec2 p=(uv-.5)*span;
    float r=clamp(ubuf.finish.x,0.0,min(span.x,span.y)*.5);
    vec2 q=abs(p)-span*.5+vec2(r);
    float depth=r-length(max(q,0.0))-min(max(q.x,q.y),0.0);
    float coverage=smoothstep(-.3,.85,depth);
    vec2 n=sign(p)*normalize(max(q,0.0)+
        (q.x>q.y?vec2(.005,.0):vec2(.0,.005)));
    float width=clamp(r*ubuf.detail.y,4.,46.);
    float edge=1.0-smoothstep(0.,width,max(depth,0.));
    float ring=exp(-abs(depth-1.2)*1.35);
    float curve=ubuf.finish.y;
    float shine=ubuf.finish.z;
    vec2 incident=ubuf.pointerPt-uv*span;
    vec2 ray=normalize(incident+vec2(.01,-.1));
    float spot=exp(-length(incident)/ubuf.detail.z)*ubuf.finish.w;
    float glint=max(0.,dot(n,normalize(vec2(-.42,-.91)+ray*spot*.75)));
    float rim=ring*(.12+.77*pow(glint,3.)+.13*abs(n.x))+
              edge*edge*(.035+.12*glint)+spot*edge*.25;
    vec2 offset=curve*edge*(n*(width*.93+8.)-ray*spot*6.)/span;
    vec2 coord=ubuf.region.xy+(uv-offset)*ubuf.region.zw;
    vec2 chroma=offset*ubuf.region.zw*ubuf.detail.x;
    vec3 light=vec3(texture(source,coord+chroma).r,texture(source,coord).g,
                    texture(source,coord-chroma).b);
    float a=clamp(ubuf.picture*curve*edge*(1.0-ring*.64),0.,.68);
    float b=clamp(shine*(rim+spot*.045),0.,.95);
    vec4 glass=vec4(light*a,a)*(1.-b)+vec4(vec3(.94,.984,1.)*b,b);
    fragColor=glass*coverage*ubuf.qt_Opacity;
}
' > "$kyrina_stage/lens.frag"; or exit 1
printf '%s' 'var shader = false
' > "$kyrina_stage/Build.js"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/GlassSettings.qml"; or exit 1
printf '%s' 'import QtQuick
import Quickshell.Services.Notifications
Item {
    id:root
    readonly property var items:server.trackedNotifications.values.slice().reverse()
    NotificationServer {
        id:server
        actionsSupported:false
        bodySupported:true
        bodyMarkupSupported:false
        persistenceSupported:true
        keepOnReload:false
        onNotification:n=>{
            n.tracked=true
            Desk.flash("bell",n.summary||n.appName,n.body||n.appName,-1,Desk.p.notifyTime*1000)
            Qt.callLater(root.limit)
        }
    }
    function limit(){
        const old=items.slice(40)
        old.forEach(n=>{if(n?.tracked)n.expire()})
    }
    Repeater {
        model:server.trackedNotifications
        Item {
            id:record
            required property var modelData
            Timer {
                interval:Math.max(1000,Math.min(2147483000,Math.round((record.modelData.expireTimeout>0?record.modelData.expireTimeout:Desk.p.notifyTime)*1000)))
                running:record.modelData.transient||record.modelData.expireTimeout>0
                onTriggered:if(record.modelData?.tracked)record.modelData.expire()
            }
        }
    }
}
' > "$kyrina_stage/Inbox.qml"; or exit 1
printf '%s' 'import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    id:toast
    readonly property var msg:Desk.banner
    color:"transparent"
    visible:!!msg && msg.screen===screen
    anchors {top:true;right:true}
    margins {top:Desk.p.position===1?Desk.p.size+Desk.p.gap+12:18;right:Desk.p.position===2?Desk.p.size+Desk.p.gap+12:18}
    WlrLayershell.namespace:"kyrina-toast"
    WlrLayershell.layer:WlrLayer.Overlay
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
    exclusionMode:ExclusionMode.Ignore
    implicitWidth:Math.min(Desk.p.toastWidth,(screen?.width||1024)-94)
    implicitHeight:96
    mask:Region {item:card;radius:20}
    readonly property Region frosting:Region {item:card;radius:20}
    BackgroundEffect.blurRegion:Desk.p.blur && !Desk.p.contrast?frosting:null
    onMsgChanged:if(msg){card.opacity=0;appear.restart()}
    NumberAnimation {id:appear;target:card;property:"opacity";to:1;duration:Desk.p.motion}
    Surface {
        id:card;anchors.fill:parent;anchors.margins:4;color:Desk.solid;radius:20
        Glyph {x:17;y:19;glyph:toast.msg?.icon||"bell";px:23;ink:Desk.accent}
        Column {
            x:52;y:15;width:parent.width-84;spacing:6
            Txt {text:toast.msg?.title||"";font.weight:Font.DemiBold;width:parent.width}
            Txt {text:toast.msg?.detail||"";font.pixelSize:13;color:Desk.mute;width:parent.width}
            Rectangle {
                visible:(toast.msg?.value??-1)>=0
                width:parent.width;height:5;radius:3;color:Desk.card
                Rectangle {height:5;radius:3;color:Desk.accent;width:parent.width*Math.min(1,Math.max(0,(toast.msg?.value||0)/100))}
            }
        }
        TapHandler {onTapped:{
            if(toast.msg?.icon==="bell"&&Desk.page!=="hub")Desk.show("hub",toast.screen)
            Desk.banner=null
        }}
    }
}
' > "$kyrina_stage/Toast.qml"; or exit 1
printf '%s' 'import QtQuick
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
' > "$kyrina_stage/SessionSettings.qml"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
// Optional: node tests.cjs from the source directory
const assert = require("node:assert/strict")
const fs = require("node:fs")
const vm = require("node:vm")
const cp = require("node:child_process")
const ctx=vm.createContext({})
for (const file of ["Niri.js","Packages.js","Logic.js","Scene.js","Icons.js","Build.js"])
    vm.runInContext(fs.readFileSync(file,"utf8"),ctx,{filename:file})
let s=ctx.empty()
function send(e){s=ctx.reduce(s,e)}
send({WorkspacesChanged:{workspaces:[
    {id:73,idx:1,output:"DP-1",is_active:true,is_focused:true},
    {id:27,idx:1,output:"HDMI-A-1",is_active:true,is_focused:false},
    {id:84,idx:2,output:"DP-1",is_active:false,is_focused:false}
]}})
send({WindowsChanged:{windows:[{id:11,workspace_id:73,app_id:"kitty",is_focused:true}]}})
assert.equal(ctx.windowMap(s)[0].output,"DP-1")
send({WorkspaceActivated:{id:84,focused:true}})
assert.equal(s.spaces.filter(x=>x.is_active).length,2)
assert.equal(s.spaces.find(x=>x.is_focused).id,84)
send({WindowOpenedOrChanged:{window:{id:11,workspace_id:27,app_id:"kitty",title:"abc"}}})
assert.equal(ctx.windowMap(s)[0].output,"HDMI-A-1")
assert.equal(ctx.windowMap(s).length,1)
send({WindowFocusChanged:{id:11}})
assert.equal(ctx.windowMap(s)[0].focused,true)
send({WindowFocusChanged:{id:null}})
assert.equal(ctx.windowMap(s)[0].focused,false)
send({WorkspaceUrgencyChanged:{id:27,urgent:true}})
assert.equal(ctx.workspaceMap(s)[1].urgent,true)
send({WindowClosed:{id:11}})
assert.equal(s.windows.length,0)
send({KeyboardLayoutsChanged:{keyboard_layouts:{names:["EN","RU"],current_idx:0}}})
send({KeyboardLayoutSwitched:{idx:1}})
assert.equal(s.layouts[s.layout],"RU")
send({OverviewOpenedOrClosed:{is_open:true}})
assert.equal(s.overview,true)
assert.equal(JSON.parse(ctx.request("workspace",27)).Action.FocusWorkspace.reference.Id,27)
assert.equal(JSON.parse(ctx.request("move",11,84)).Action.MoveWindowToWorkspace.window_id,11)
assert.equal(ctx.request("move",11,"bad"),"")
assert.equal(ctx.request("focus","bad"),"")
assert.equal(ctx.request("unknown",1),"")
for(let i=0;i<3;i++){
    const p=ctx.defaults(i)
    assert.equal(JSON.stringify(ctx.restore(JSON.parse(JSON.stringify(p)),i)),JSON.stringify(p))
    assert.equal(ctx.restore({pins:["a","a",false]},i).pins.length,1)
    for(let j=0;j<=4;j++) for(let k=0;k<=3;k++){
        const opts=Object.assign({},p,{promptStyle:k,termColor:j,clockPrompt:true,termClear:30,termBlur:true})
        const a=ctx.kitty(opts,"#bb88ff")
        assert.equal(a[0],"kitty")
        assert.equal(a[a.length-3],"fish")
        assert.equal(a[a.length-2],"-C")
        assert.equal(a.includes("background_opacity=0.70"),true)
        assert.equal(a.includes("background_blur=1"),true)
        assert.equal(a.join("").includes("undefined"),false)
        if(i===0 && j===0)cp.execFileSync("fish",["--no-config","--no-execute","-c",a[a.length-1]])
    }
}
assert.equal(ctx.calendar(2024,1).filter(Boolean).length,29)
assert.equal(ctx.calendar(2025,1).filter(Boolean).length,28)
assert.equal(ctx.matches([{name:"Firefox",id:"firefox"}],"ff",[]).length,1)
console.log("Kyrina · IPC, desktop, profiles and Kitty tests OK")

for (const d of ctx.catalog){
    for(let i=0;i<3;i++){
        const p=ctx.defaults(i)
        assert.equal(Object.hasOwn(p,d.k),true)
        assert.equal(ctx.coerce(d.k,p[d.k],null),p[d.k])
        if(d.lo!==undefined){
            assert.equal(ctx.coerce(d.k,d.lo-100,null),d.lo)
            assert.equal(ctx.coerce(d.k,d.hi+100,null),d.hi)
            assert.equal(ctx.coerce(d.k,NaN,p[d.k]),p[d.k])
        }else if(d.r){
            assert.equal(d.r.length,d.e.length)
            assert.equal(ctx.coerce(d.k,d.r.length,null),null)
        }
    }
}
for (let n=0;n<5;n++){
    const p=ctx.merge(ctx.defaults(0),ctx.sizeBundle(n))
    assert.equal(ctx.sizeMatch(p,n),true)
    const cloned=ctx.restore(JSON.parse(JSON.stringify(p)),0)
    assert.equal(ctx.sizeMatch(cloned,n),true)
}
const simple=ctx.defaults(1)
assert.equal(ctx.merge(simple,{font:13.5}).font,13.5)
assert.equal(ctx.merge(simple,{uiScale:500}).uiScale,145)
assert.equal(ctx.merge(simple,{uiScale:1}).uiScale,80)
assert.equal(ctx.merge(simple,{xyz:1}),simple)
assert.equal(ctx.filtered("fish",10,false,[],[]).length,13)
assert.equal(ctx.filtered("толщина курсора",5,false,[],[]).some(d=>d.k==="beamSize"),true)
assert.equal(ctx.filtered("",-1,true,["panelTint","dockHot"],[]).length,2)
for(let mode=0;mode<4;mode++){
    const p=ctx.merge(simple,{fishKeys:mode,promptStyle:mode,fishPrivate:true,fishWrap:true,
        splitPad:true,padTop:3.5,padRight:14,padBottom:6,padLeft:22.5})
    const args=ctx.kitty(p,"#cadcff")
    const init=ctx.fishInit(p)
    assert.equal(args.includes("window_padding_width=3.5 14 6 22.5"),true)
    assert.equal(args.includes("shell=fish --private -C \'"+init+"\'"),true)
    assert.equal(args.slice(-4).join("|"),"fish|--private|-C|"+init)
    assert.equal(/[\'$]/.test(init),false)
    assert.equal(init.includes("set -U"),false)
    cp.execFileSync("fish",["--no-config","--no-execute","-c",init])
}
const hw={ok:true,sudo:true,installed:["firefox"],available:ctx.entries.flatMap(e=>e.names),
    core:["linux-firmware","amd-ucode"],cpu:"AuthenticAMD",kernel:"linux-lts",gpu:["AMD","NVIDIA"],dkms:false}
const ids=["firefox","linux-firmware","intel-ucode","amd-ucode","vulkan-intel","vulkan-radeon","nvidia-open","nvidia-open-lts","xdg-desktop-portal-hyprland",";echo", "git"]
assert.equal(ctx.command(ids,hw,true,false,false).length,0)
const cmd=ctx.command(ids,hw,true,false,true)
assert.equal(cmd.join(" "),"/usr/bin/sudo /usr/bin/pacman -S --needed core/linux-firmware core/amd-ucode extra/vulkan-radeon extra/nvidia-open-lts extra/git")
assert.equal(ctx.command([],hw,true,false,false).length,0)
assert.equal(ctx.command(["git"],{...hw,ok:false},true,false,false).length,0)
assert.equal(ctx.command(["git"],{...hw,sudo:false},true,false,false).length,0)
assert.equal(ctx.command(["git"],{...hw,available:[]},true,false,false).length,0)
assert.equal(ctx.command(["git"],hw,true,true,false)[2],"-Syu")
assert.equal(ctx.command(["firefox","../../etc"],hw,true,false,true).length,0)
assert.equal(ctx.command(["nvidia-open-lts"],{...hw,dkms:true},true,false,true).length,0)
assert.equal(ctx.command(["git","git"],hw,true,false,false).length,5)
assert.equal(ctx.fishInstall(cmd,true)[0],"/usr/bin/fish")
for(const en of [true,false]){
    const child=ctx.fishInstall(cmd,en)
    assert.equal(child[3].includes("--noconfirm"),false)
    cp.execFileSync("fish",["--no-config","--no-execute","-c",child[3]])
}
console.log("Kyrina · settings, Fish, package selection and hardware gates OK")
' > "$kyrina_stage/tests.cjs"; or exit 1
printf '%s' 'import QtQuick
Column {
    width:parent.width;spacing:Desk.p.rowGap
    TerminalPreview {width:parent.width}
    Flow {
        width:parent.width;spacing:6
        Btn {text:Desk.tr("Запустить Fish","Launch Fish");glyph:"fish";active:true;onClicked:Desk.terminal()}
        Btn {text:Desk.tr("Окно Kitty","Kitty window");glyph:"terminal";soft:true;onClicked:Desk.tab=5}
        Btn {glyph:"reset";tip:Desk.tr("Сбросить Fish","Reset Fish");onClicked:Desk.resetGroup(10)}
    }
    Hint {text:Desk.tr("Новые вкладки наследуют настройки на момент запуска окна. Настройки действуют в Kyrina и не меняют config.fish.","New tabs inherit the profile active at window launch. Kyrina leaves config.fish unchanged.")}
    Repeater {
        model:["promptStyle","fishSymbol","fishColor","fishDepth","fishWrap","fishGitDirty","fishGitNew","clockPrompt","fishKeys","greeting","hints","fishSuggestColor","fishPrivate"]
        TuningControl {
            required property string modelData
            descriptor:Desk.specs[modelData]
            visible:(!["fishSymbol","fishColor","fishDepth","fishWrap"].includes(modelData)||Desk.p.promptStyle>0)
                && (!["fishGitDirty","fishGitNew"].includes(modelData)||Desk.p.promptStyle===3)
                && (modelData!=="fishSuggestColor"||Desk.p.hints)
        }
    }
}
' > "$kyrina_stage/FishSetup.qml"; or exit 1
printf '%s' 'import QtQuick
Column {
    id:choice
    required property var descriptor
    width:parent.width
    readonly property var d:descriptor
    readonly property string caption:Desk.english?d.en:d.ru
    Loader {
        width:parent.width
        sourceComponent:choice.d.r?pick:choice.d.lo!==undefined?numeric:toggle
    }
    Component {id:numeric;Range {field:choice.d.k;label:choice.caption}}
    Component {id:toggle;Flip {field:choice.d.k;text:choice.caption}}
    Component {id:pick;Choose {field:choice.d.k;title:choice.caption;options:Desk.english?choice.d.e:choice.d.r}}
}
' > "$kyrina_stage/TuningControl.qml"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import "Logic.js" as Logic
Item {
    id:all
    required property var groups
    readonly property var rows:visible?Logic.filtered(search.text,Desk.filterGroup,Desk.filterStars,Desk.stars,groups):[]
    function startSearch(){search.forceActiveFocus();search.selectAll()}
    Column {
        id:header;spacing:8;width:parent.width
        Row {
            spacing:7;width:parent.width
            TextField {
                id:search;width:parent.width-92;height:40
                text:Desk.queryText;leftPadding:12;rightPadding:12;font.pixelSize:14
                placeholderText:Desk.tr("Поиск по настройкам  ·  Ctrl+F","Search settings  ·  Ctrl+F")
                color:Desk.fg;placeholderTextColor:Desk.mute
                background:Rectangle {color:Desk.card;radius:13;border.color:search.activeFocus?Desk.accent:Desk.line}
                onTextEdited:{Desk.queryText=text;list.positionViewAtBeginning()}
                Keys.onEscapePressed:{if(text){clear();Desk.queryText=""}else Desk.dismiss()}
                Connections {target:Desk;function onQueryTextChanged(){if(search.text!==Desk.queryText)search.text=Desk.queryText}}
            }
            Btn {width:37;height:40;glyph:"close";tip:Desk.tr("Очистить фильтры","Clear filters");onClicked:{search.clear();Desk.catalog(-1,false)}}
            Btn {width:37;height:40;glyph:"fave";active:Desk.filterStars;tip:Desk.tr("Избранное","Favorites");onClicked:Desk.filterStars=!Desk.filterStars}
        }
        Flow {
            width:parent.width;spacing:4
            Repeater {
                model:[-1,0,6,1,2,3,4,5,10,7]
                Btn {
                    required property int modelData
                    height:30
                    text:modelData===-1?Desk.tr("Все","All"):all.groups[modelData]
                    active:Desk.filterGroup===modelData
                    soft:!active
                    onClicked:{Desk.filterGroup=modelData;list.positionViewAtBeginning()}
                }
            }
        }
        Row {
            width:parent.width;spacing:8
            Txt {
                width:parent.width-resetButton.width-12;height:32
                text:Desk.tr("Параметров  ","Settings  ")+all.rows.length+" / "+Logic.catalog.length
                color:Desk.mute;font.pixelSize:13
            }
            Btn {
                id:resetButton;visible:Desk.filterGroup>=0;height:32
                glyph:"reset";text:Desk.tr("Сброс раздела","Reset section")
                onClicked:if(Desk.filterGroup>=0)Desk.resetGroup(Desk.filterGroup)
            }
        }
    }
    ListView {
        id:list
        anchors {top:header.bottom;topMargin:6;bottom:parent.bottom;left:parent.left;right:parent.right}
        model:all.rows;clip:true;spacing:Desk.p.rowGap
        boundsBehavior:Flickable.StopAtBounds
        ScrollBar.vertical:ScrollBar{}
        delegate:Rectangle {
            id:line
            required property var modelData
            readonly property string keyName:modelData.k
            readonly property bool changed:Desk.p[keyName]!==Desk.factory[keyName]
            radius:Math.min(Desk.p.radius,15);color:Desk.card
            width:list.width-12;height:body.implicitHeight+20
            Column {
                id:body;x:14;y:9;width:parent.width-28;spacing:3
                Row {
                    width:parent.width;spacing:4
                    Txt {
                        width:parent.width-78;height:30;font.pixelSize:12
                        text:all.groups[line.modelData.g]+(line.changed?Desk.tr("    ·    изменено","    ·    edited"):"")
                        color:line.changed?Desk.accent:Desk.mute
                    }
                    Btn {
                        width:32;height:30;glyph:"reset";px:15;enabled:line.changed
                        tip:Desk.tr("Сбросить значение","Restore default")
                        onClicked:Desk.resetOne(line.keyName)
                    }
                    Btn {
                        width:32;height:30;glyph:"fave";px:16
                        active:Desk.stars.includes(line.keyName)
                        tip:active?Desk.tr("Убрать из избранного","Unfavorite"):Desk.tr("В избранное","Favorite")
                        onClicked:Desk.favorite(line.keyName)
                    }
                }
                TuningControl {descriptor:line.modelData}
            }
        }
        Hint {
            visible:list.count===0;anchors.centerIn:parent;horizontalAlignment:Text.AlignHCenter
            text:Desk.filterStars?Desk.tr("Отметьте нужные параметры звёздочкой в общем списке.","Star a setting in the full list to keep it here."):Desk.tr("Совпадений нет. Попробуйте другую фразу или сбросьте фильтр.","No matches. Try a different term or clear the filter.")
        }
    }
}
' > "$kyrina_stage/AllSettings.qml"; or exit 1
printf '%s' 'import QtQuick
import "Logic.js" as Logic
Column {
    id:quick;spacing:Desk.p.rowGap
    Item {
        width:parent.width;height:Math.max(132,Math.min(208,width*.31));clip:true
        Backdrop {anchors.fill:parent;small:true}
        Surface {
            width:Desk.p.position===1?parent.width-24:Math.min(28,Desk.p.size*.4)
            height:Desk.p.position===1?Math.min(26,Desk.p.size*.42):parent.height-22
            x:Desk.p.position===2?parent.width-width-12:12;y:10
            Image {anchors.centerIn:parent;width:18;height:18;fillMode:Image.PreserveAspectFit;source:Qt.resolvedUrl("kyrina-fastfetch.png")}
        }
        Column {
            anchors.centerIn:parent;spacing:3
            Txt {anchors.horizontalCenter:parent.horizontalCenter;color:"white";font.pixelSize:Math.min(54,22+Desk.p.clockSize*.18);font.weight:Font.Light;text:Desk.hhmm}
            Txt {anchors.horizontalCenter:parent.horizontalCenter;color:"white";text:Desk.names[Desk.index]+"    /    "+Wm.name+"    /    "+Desk.p.uiScale+"%";font.pixelSize:12}
        }
        Surface {
            visible:Desk.p.dock
            readonly property real s:Math.min(24,8+Desk.p.dockSize*.18)
            readonly property bool side:Desk.p.dockEdge===1
            width:side?s+10:4*s+28;height:side?4*s+28:s+10
            x:side?(Desk.p.position===2?10:parent.width-width-10):(parent.width-width)/2
            y:side?(parent.height-height)/2:parent.height-height-8
            Grid {
                anchors.centerIn:parent;spacing:6;columns:parent.side?1:4
                Repeater {
                    model:["apps","terminal","window","tune"]
                    Glyph {required property string modelData;glyph:modelData;px:Math.round(8+Desk.p.dockSize*.18);ink:Desk.fg}
                }
            }
        }
    }
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:Desk.names
            Btn {
                required property int index
                required property string modelData
                text:modelData;active:index===Desk.index;soft:!active;onClicked:Desk.choose(index)
            }
        }
        Btn {glyph:"fave";text:Desk.tr("Мои","Favorites")+"  "+Desk.stars.length;onClicked:Desk.catalog(-1,true)}
    }
    Section {text:Desk.tr("Размер интерфейса","Interface size")}
    Row {
        width:parent.width;spacing:7
        Repeater {
            model:["XS","S","M","L","XL"]
            Btn {
                required property int index
                required property string modelData
                width:(parent.width-28)/5;height:48
                text:modelData;active:Logic.sizeMatch(Desk.p,index);soft:!active
                tip:Logic.sizeBundle(index).uiScale+"%"
                onClicked:Desk.apply(Logic.sizeBundle(index))
            }
        }
    }
    Hint {text:Desk.tr("Меняет размеры панели, дока, часов, окон Kyrina и текста Fish. Стрелка вверху отменит весь набор.","Changes the panel, dock, clock, Kyrina windows and Fish text together. Use Undo to revert the whole set.")}
    Range {field:"uiScale";label:Desk.tr("Только окна Kyrina","Kyrina windows only")}
    Section {text:Desk.tr("Раскладка рабочего стола","Desktop layout")}
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:[Desk.tr("Сверху","Top bar"),Desk.tr("Слева","Left rail"),Desk.tr("Справа","Right rail")]
            Btn {required property string modelData;required property int index;text:modelData;glyph:"panel";soft:true;onClicked:Desk.apply(Logic.place(index))}
        }
    }
    Section {text:Desk.tr("Поверхности","Surface finish")}
    Flow {
        width:parent.width;spacing:7
        Repeater {
            model:["Liquid Glass",Desk.tr("Матовые","Frosted"),Desk.tr("Непрозрачные","Opaque")]
            Btn {required property string modelData;required property int index;text:modelData;glyph:"drop";soft:true;onClicked:Desk.apply(Logic.material(index))}
        }
    }
    Flip {field:"light";text:Desk.tr("Светлая тема","Light theme")}
    Flip {field:"autoHide";text:Desk.tr("Автоскрытие дока","Auto-hide dock")}
    Flow {
        width:parent.width;spacing:7
        Btn {glyph:"fish";soft:true;text:"Fish";onClicked:Desk.tab=10}
        Btn {glyph:"package";soft:true;text:Desk.tr("Программы и драйверы","Apps and drivers");onClicked:Desk.tab=11}
        Btn {glyph:"search";active:true;text:Desk.tr("Все параметры","All settings");onClicked:Desk.catalog(-1,false)}
    }
}
' > "$kyrina_stage/QuickSetup.qml"; or exit 1
printf '%s' '// SPDX-License-Identifier: GPL-3.0-only
// All installation targets are constants. Search and hardware labels are display-only.
var entries=[
    {"id":"linux-firmware","g":0,"names":["linux-firmware"],"title":"Linux Firmware","ru":"Прошивки устройств, включая многие сетевые адаптеры","en":"Device firmware including many network adapters","gate":""},
    {"id":"intel-ucode","g":0,"names":["intel-ucode"],"title":"Intel Microcode","ru":"Микрокод CPU Intel. Проверьте загрузку микрокода после перезагрузки","en":"Intel CPU microcode. Verify it loads on the next boot","gate":"intelcpu"},
    {"id":"amd-ucode","g":0,"names":["amd-ucode"],"title":"AMD Microcode","ru":"Микрокод CPU AMD. Проверьте загрузку микрокода после перезагрузки","en":"AMD CPU microcode. Verify it loads on the next boot","gate":"amdcpu"},
    {"id":"mesa","g":0,"names":["mesa"],"title":"Mesa","ru":"OpenGL для встроенной графики Intel и карт AMD","en":"OpenGL for Intel integrated graphics and AMD GPUs","gate":""},
    {"id":"vulkan-intel","g":0,"names":["vulkan-intel"],"title":"Intel Vulkan","ru":"Для совместимой графики Intel","en":"For compatible Intel GPUs","gate":"intel"},
    {"id":"vulkan-radeon","g":0,"names":["vulkan-radeon"],"title":"AMD Vulkan · RADV","ru":"Для совместимой графики AMD с amdgpu","en":"For supported AMD GPUs using amdgpu","gate":"amd"},
    {"id":"nvidia-open","g":0,"names":["nvidia-open"],"title":"NVIDIA Open · linux","ru":"Только Turing и новее, стандартное ядро linux","en":"Turing or newer only, stock linux kernel","gate":"nv"},
    {"id":"nvidia-open-lts","g":0,"names":["nvidia-open-lts"],"title":"NVIDIA Open · linux-lts","ru":"Только Turing и новее, ядро linux-lts","en":"Turing or newer only, linux-lts kernel","gate":"nvlts"},
    {"id":"sof-firmware","g":0,"names":["sof-firmware"],"title":"SOF Firmware","ru":"Прошивка для аудиоустройств Sound Open Firmware","en":"Firmware for Sound Open Firmware audio devices","gate":""},
    {"id":"pipewire-audio","g":1,"names":["pipewire-audio","wireplumber","pipewire-pulse"],"title":"PipeWire","ru":"Звук и совместимость PulseAudio. Возможна замена текущего аудиосервера","en":"Audio and PulseAudio support. May replace your sound server","gate":""},
    {"id":"pavucontrol","g":1,"names":["pavucontrol"],"title":"PulseAudio Volume Control","ru":"Выбор микрофона и громкость отдельных программ","en":"Input selection and per-app mixing","gate":""},
    {"id":"bluez","g":1,"names":["bluez","bluez-utils"],"title":"Bluetooth","ru":"Служба и bluetoothctl. После установки нужна bluetooth.service","en":"Daemon and bluetoothctl. Requires bluetooth.service","gate":""},
    {"id":"networkmanager","g":1,"names":["networkmanager"],"title":"NetworkManager","ru":"Wi-Fi и nmcli. Не включайте два сетевых менеджера одновременно","en":"Wi-Fi and nmcli. Avoid running multiple network managers","gate":""},
    {"id":"brightnessctl","g":1,"names":["brightnessctl"],"title":"Brightnessctl","ru":"Яркость доступных подсветок","en":"Backlight control","gate":""},
    {"id":"xdg-desktop-portal-gtk","g":1,"names":["xdg-desktop-portal-gtk"],"title":"GTK Portal","ru":"Выбор файлов для приложений Wayland","en":"File dialogs for Wayland apps","gate":""},
    {"id":"xdg-desktop-portal-gnome","g":1,"names":["xdg-desktop-portal-gnome"],"title":"GNOME Portal · Niri","ru":"Портал демонстрации экрана для Niri","en":"Screen sharing portal for Niri","gate":"niri"},
    {"id":"xdg-desktop-portal-hyprland","g":1,"names":["xdg-desktop-portal-hyprland"],"title":"Hyprland Portal","ru":"Портал демонстрации экрана для Hyprland","en":"Screen sharing portal for Hyprland","gate":"hypr"},
    {"id":"firefox","g":2,"names":["firefox"],"title":"Firefox","ru":"Веб-браузер","en":"Web browser","gate":""},
    {"id":"thunar","g":2,"names":["thunar"],"title":"Thunar","ru":"Лёгкий файловый менеджер","en":"Lightweight file manager","gate":""},
    {"id":"dolphin","g":2,"names":["dolphin"],"title":"Dolphin","ru":"Файловый менеджер KDE","en":"KDE file manager","gate":""},
    {"id":"kate","g":2,"names":["kate"],"title":"Kate","ru":"Редактор текста и исходного кода","en":"Text and source code editor","gate":""},
    {"id":"telegram-desktop","g":2,"names":["telegram-desktop"],"title":"Telegram Desktop","ru":"Мессенджер","en":"Messaging","gate":""},
    {"id":"flatpak","g":2,"names":["flatpak"],"title":"Flatpak","ru":"Управление приложениями Flatpak","en":"Flatpak package management","gate":""},
    {"id":"ark","g":2,"names":["ark","7zip"],"title":"Ark + 7-Zip","ru":"Архиватор с графическим интерфейсом","en":"Graphical archive manager","gate":""},
    {"id":"mpv","g":3,"names":["mpv"],"title":"mpv","ru":"Видеоплеер","en":"Video player","gate":""},
    {"id":"gimp","g":3,"names":["gimp"],"title":"GIMP","ru":"Редактирование изображений","en":"Image editor","gate":""},
    {"id":"obs-studio","g":3,"names":["obs-studio"],"title":"OBS Studio","ru":"Запись экрана и трансляции","en":"Screen recording and streaming","gate":""},
    {"id":"grim","g":3,"names":["grim","slurp"],"title":"Grim + Slurp","ru":"Снимки выделенной области на совместимых композиторах","en":"Region screenshots on compatible compositors","gate":""},
    {"id":"git","g":4,"names":["git"],"title":"Git","ru":"Репозитории и ветка Git в приглашении Fish","en":"Repositories and Git branch in Fish","gate":""},
    {"id":"ttf-jetbrains-mono","g":4,"names":["ttf-jetbrains-mono"],"title":"JetBrains Mono","ru":"Моноширинный шрифт Kitty","en":"Monospace font for Kitty","gate":""},
    {"id":"wl-clipboard","g":4,"names":["wl-clipboard"],"title":"wl-clipboard","ru":"Буфер обмена Wayland из Fish","en":"Wayland clipboard from Fish","gate":""},
    {"id":"btop","g":4,"names":["btop"],"title":"btop","ru":"Монитор ресурсов в терминале","en":"Terminal resource monitor","gate":""}
]
function permitted(d,h,niri){
    switch(d.gate){
    case "intelcpu":return h.cpu==="GenuineIntel"
    case "amdcpu":return h.cpu==="AuthenticAMD"
    case "amd":return h.gpu.includes("AMD")
    case "intel":return h.gpu.includes("Intel")
    case "nv":return h.gpu.includes("NVIDIA")&&h.kernel==="linux"&&!h.dkms
    case "nvlts":return h.gpu.includes("NVIDIA")&&h.kernel==="linux-lts"&&!h.dkms
    case "niri":return niri
    case "hypr":return !niri
    case "":return true
    default:return false
    }
}
function missing(d,h){return d.names.filter(n=>!h.installed.includes(n))}
function possible(d,h,niri){
    return !!h.ok && permitted(d,h,niri) && missing(d,h).length>0 &&
        missing(d,h).every(n=>h.available.includes(n))
}
function targets(ids,h,niri){
    const names=[]
    for(const d of entries){
        if(!ids.includes(d.id)||!possible(d,h,niri))continue
        for(const n of missing(d,h)){
            if(!names.includes(n))names.push(n)
        }
    }
    return names
}
function command(ids,h,niri,upgrade,accepted){
    const list=targets(ids,h,niri)
    if(!list.length || !h.ok || !h.sudo)return []
    if(list.some(n=>n.startsWith("nvidia-open"))&&!accepted)return []
    const args=["/usr/bin/sudo","/usr/bin/pacman",upgrade?"-Syu":"-S","--needed"]
    for(const n of list){
        if(!/^[a-z0-9][a-z0-9.+_-]*$/.test(n))return []
        args.push((h.core.includes(n)?"core/":"extra/")+n)
    }
    return args
}
function fishInstall(args,en){
    if(!args.length)return []
    const cmd=args.join(" ")
    const ask=en?"Press Enter to close":"Нажмите Enter, чтобы закрыть"
    const done=en?"Installation completed":"Установка завершена"
    const warn=en?"Cancelled or failed. Check pacman output.":"Отменено или произошла ошибка. Проверьте вывод pacman."
    const job=\'echo "\' + cmd + \'"; \'+cmd+\'; set -l result $status; if test $result -eq 0; echo "\'+done+\'"; else; echo "\'+warn+\'"; end; read -P "\'+ask+\' " reply; exit $result\'
    return ["/usr/bin/fish","--no-config","-c",job]
}
' > "$kyrina_stage/Packages.js"; or exit 1
printf '%s' '#!/usr/bin/env python3
"""Local read-only inventory for Kyrina. No synchronization, sudo or hardware changes."""
import json
import os
import platform
import subprocess
import sys
from pathlib import Path

def readfile(path):
    try:
        return Path(path).read_text(encoding="utf-8",errors="replace").strip()
    except OSError:
        return ""

def run(*args):
    return subprocess.run(["/usr/bin/pacman",*args],env={**os.environ,"LC_ALL":"C"},
                          capture_output=True,text=True,timeout=12,check=True).stdout

def inventory(names):
    cpu=next((s.split(":",1)[1].strip() for s in readfile("/proc/cpuinfo").splitlines()
              if s.startswith("vendor_id") and ":" in s),"")
    gpu=[]
    display=[]
    for folder in sorted(Path("/sys/bus/pci/devices").glob("*")):
        if not readfile(folder/"class").startswith("0x03"):
            continue
        vendor=readfile(folder/"vendor")
        brand={"0x1002":"AMD","0x8086":"Intel","0x10de":"NVIDIA"}.get(vendor,vendor)
        if brand not in gpu:
            gpu.append(brand)
        driver=(folder/"driver").resolve().name if (folder/"driver").exists() else "—"
        display.append(f"{brand} {readfile(folder/\'device\')} · {driver}")
    kernel=readfile(Path("/usr/lib/modules") / platform.release() / "pkgbase")
    state=dict(cpu=cpu,gpu=gpu,display=display,kernel=kernel,release=platform.release(),
               sudo=os.access("/usr/bin/sudo",os.X_OK),ok=False,installed=[],available=[],core=[],dkms=False)
    try:
        if platform.freedesktop_os_release().get("ID")!="arch":
            state["error"]="arch"
            return state
        installed=set(run("-Qq").splitlines())
        state["installed"]=sorted(installed&names)
        state["dkms"]=any(n.startswith("nvidia") and n.endswith("-dkms") for n in installed)
        available=set()
        core=set()
        for line in run("-Sl","core","extra").splitlines():
            parts=line.split()
            if len(parts)<2 or parts[1] not in names:
                continue
            if parts[0] in ("core","extra"):
                available.add(parts[1])
            if parts[0]=="core":
                core.add(parts[1])
        state.update(available=sorted(available),core=sorted(core),ok=bool(available))
    except (OSError,subprocess.SubprocessError,ValueError) as exc:
        state["error"]=type(exc).__name__
    return state

if __name__=="__main__":
    print(json.dumps(inventory(set(sys.argv[1:]))))
' > "$kyrina_stage/inventory.py"; or exit 1
printf '%s' 'import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "Packages.js" as Packages
import "Logic.js" as Logic

Column {
    id:shop
    spacing:Desk.p.rowGap
    property int group:2
    property var selection:[]
    property bool review:false
    property bool updateAll:false
    property bool confirmed:false
    property bool dirty:true
    property string outcome:""
    property var hw:({ok:false,installed:[],available:[],gpu:[],display:[],core:[]})
    readonly property var pending:Packages.targets(selection,hw,Wm.niri)
    readonly property bool driver:pending.some(n=>n.startsWith("nvidia-open"))
    readonly property var args:Packages.command(selection,hw,Wm.niri,updateAll,confirmed)
    readonly property bool busy:scanner.running || transaction.running
    readonly property var categories:[Desk.tr("Драйверы","Drivers"),Desk.tr("Система","System"),
        Desk.tr("Приложения","Apps"),Desk.tr("Медиа","Media"),Desk.tr("Инструменты","Tools")]
    readonly property var cards:Packages.entries.filter(d=>{
        const q=search.text.trim().toLowerCase()
        return q?([d.title,d.names.join(" "),d.ru,d.en].join(" ").toLowerCase().includes(q)):d.g===group
    })
    function refresh(){
        if(busy)return
        dirty=false
        review=false;confirmed=false;selection=[];updateAll=false
        hw={ok:false,installed:[],available:[],gpu:[],display:[],core:[]}
        scanner.running=true
    }
    function toggle(entry){
        if(busy||!Packages.possible(entry,hw,Wm.niri))return
        selection=selection.includes(entry.id)?selection.filter(v=>v!==entry.id):selection.concat([entry.id])
        review=false;confirmed=false
    }
    function run(){
        if(!review||!args.length||busy)return
        const program=Packages.fishInstall(args,Desk.english)
        if(!program.length)return
        transaction.command=Logic.kitty(Desk.p,Desk.accent.toString(),program)
        outcome=""
        transaction.running=true
        Desk.dismiss()
    }
    onVisibleChanged:if(visible && dirty)Qt.callLater(refresh)
    Component.onCompleted:if(visible)Qt.callLater(refresh)
    Process {
        id:scanner
        command:["/usr/bin/python3","-I","-B",Quickshell.shellPath("inventory.py")].concat(Packages.entries.reduce((all,item)=>all.concat(item.names),[]))
        stdout:SplitParser {onRead:line=>{try{shop.hw=JSON.parse(line)}catch(e){console.warn("inventory",e)}}}
    }
    Process {
        id:transaction
        onExited:(code,status)=>{
            shop.outcome=code===0?Desk.tr("Окно Fish закрыто. Сверьте статусы в каталоге.","Fish closed. Check the package list."):Desk.tr("Установка прервана. Сверьте пакеты.","Installation interrupted. Check installed packages.")
            shop.dirty=true
            if(shop.visible)Qt.callLater(shop.refresh)
        }
    }
    Row {
        width:parent.width;spacing:7
        TextField {
            id:search;width:parent.width-49;height:38
            placeholderText:Desk.tr("Искать программу или пакет во всех разделах","Search all apps and packages")
            color:Desk.fg;placeholderTextColor:Desk.mute;leftPadding:12
            background:Rectangle {radius:14;color:Desk.card;border.color:search.activeFocus?Desk.accent:Desk.line}
        }
        Btn {glyph:"reset";enabled:!shop.busy;tip:Desk.tr("Обновить список и очистить выбор","Rescan and clear selection");onClicked:shop.refresh()}
    }
    Hint {
        text:scanner.running?Desk.tr("Проверяю локальную базу pacman…","Reading pacman databases…"):
            transaction.running?Desk.tr("Подтвердите операцию в окне Fish.","Review the transaction in Fish."):
            !shop.hw.ok?(shop.hw.error==="arch"?Desk.tr("Установка доступна в Arch Linux.","Installation requires Arch Linux."):Desk.tr("Базы core и extra недоступны. Проверьте pacman.","Cannot read core and extra. Check pacman.")):
            !shop.hw.sudo?Desk.tr("Для установки нужен sudo.","Install requires sudo."):
            [shop.hw.cpu,shop.hw.kernel||shop.hw.release].concat(shop.hw.display).filter(Boolean).join("   /   ")
    }
    Hint {visible:!!shop.outcome;text:shop.outcome}
    Flow {
        width:parent.width;spacing:5
        Repeater {
            model:shop.categories
            Btn {
                required property string modelData
                required property int index
                text:modelData;active:!search.text && shop.group===index;soft:!active
                onClicked:{search.clear();shop.group=index;shop.review=false}
            }
        }
    }
    Flow {
        width:parent.width;spacing:6
        Btn {
            text:shop.review?Desk.tr("К выбору","Back"):Desk.tr("К установке","Review")+"  ·  "+shop.pending.length
            glyph:"package";active:shop.pending.length>0;enabled:!shop.busy && shop.pending.length>0
            onClicked:shop.review=!shop.review
        }
        Btn {
            visible:shop.pending.length>0;glyph:"close";text:Desk.tr("Снять выбор","Clear")
            enabled:!shop.busy;onClicked:{shop.selection=[];shop.review=false;shop.confirmed=false}
        }
    }
    Column {
        width:parent.width;spacing:12;visible:shop.review
        Section {text:Desk.tr("Проверка установки","Review packages")}
        Hint {text:shop.pending.join("  ·  ");color:Desk.accent}
        Hint {text:Desk.tr("Проверьте список зависимостей и возможные замены в Fish. Если база устарела, выберите полное обновление системы. Службы и автозагрузку Kyrina не меняет.","Review dependencies and replacements in Fish. If databases are out of date, select a full upgrade. Kyrina does not enable services or change autostart.")}
        Btn {
            text:Desk.tr("Обновить всю систему","Full system upgrade")+"  ·  -Syu"
            active:shop.updateAll;soft:!active;glyph:active?"check":"add"
            onClicked:shop.updateAll=!shop.updateAll
        }
        Hint {
            visible:shop.driver
            text:Desk.tr("NVIDIA Open требует Turing или новее. Сверьте модель карты и ядро. Для Pascal и более старых карт этот пакет не подходит.","NVIDIA Open needs Turing or newer. Verify the model and kernel. Pascal and older GPUs are unsupported.")
        }
        Btn {
            visible:shop.driver;active:shop.confirmed;soft:!active;glyph:active?"check":"add"
            text:Desk.tr("Совместимость проверена","Compatibility verified")
            onClicked:shop.confirmed=!shop.confirmed
        }
        Hint {visible:shop.args.length>0;text:shop.args.join(" ");wrapMode:Text.WrapAnywhere}
        Btn {
            text:Desk.tr("Продолжить в Fish","Continue in Fish");glyph:"fish";active:true
            enabled:shop.args.length>0&&!shop.busy
            onClicked:shop.run()
        }
    }
    Column {
        width:parent.width;spacing:8;visible:!shop.review
        Hint {
            visible:shop.group===0 && !search.text
            text:Desk.tr("Список учитывает производителя CPU и GPU. Проверьте точную модель перед установкой. Для NVIDIA поддержаны ядра linux и linux-lts без DKMS.","Filtered by CPU and GPU vendor. Verify the model before installing. NVIDIA options cover linux and linux-lts without DKMS.")
        }
        Repeater {
            model:shop.cards
            Rectangle {
                id:pkg
                required property var modelData
                readonly property bool selected:shop.selection.includes(modelData.id)
                readonly property bool allowed:Packages.permitted(modelData,shop.hw,Wm.niri)
                readonly property bool done:!Packages.missing(modelData,shop.hw).length
                readonly property bool available:Packages.possible(modelData,shop.hw,Wm.niri)
                width:parent.width;height:info.implicitHeight+24;radius:Math.min(Desk.p.radius,18)
                color:selected?Desk.subtle:Desk.card
                Column {
                    id:info;x:13;y:12;spacing:4;width:parent.width-75
                    Txt {width:parent.width;text:pkg.modelData.title;font.weight:Font.DemiBold}
                    Hint {text:Desk.english?pkg.modelData.en:pkg.modelData.ru}
                    Hint {
                        font.pixelSize:12
                        color:pkg.selected||pkg.done?Desk.accent:Desk.mute
                        text:pkg.modelData.names.join("  ")+"   ·   "+(pkg.done?Desk.tr("установлено","installed"):
                            !pkg.allowed?Desk.tr("другая конфигурация","different setup"):!pkg.available?Desk.tr("недоступно","unavailable"):
                            pkg.selected?Desk.tr("выбрано","selected"):Desk.tr("доступно","available"))
                    }
                }
                Btn {
                    anchors.right:parent.right;anchors.rightMargin:12;anchors.verticalCenter:parent.verticalCenter
                    glyph:pkg.selected||pkg.done?"check":"add";active:pkg.selected;soft:!active
                    enabled:!shop.busy && pkg.available
                    tip:pkg.modelData.title;onClicked:shop.toggle(pkg.modelData)
                }
            }
        }
        Hint {visible:!shop.cards.length;text:Desk.tr("В каталоге нет совпадений.","No matches in catalog.")}
        Btn {
            visible:shop.pending.length>0;text:Desk.tr("Проверить выбор","Review selection")+"  ·  "+shop.pending.length;glyph:"package";soft:true
            onClicked:{shop.review=true}
        }
    }
}
' > "$kyrina_stage/Software.qml"; or exit 1
printf '%s' '#!/usr/bin/env fish
# SPDX-License-Identifier: GPL-3.0-only
cd (status dirname); or exit 1
set -l baker /usr/lib/qt6/bin/qsb
if not test -x "$baker"
    echo \'Kyrina · lightweight mode. Install qt6-shadertools for refraction.\' >&2
    exit 0
end
set -l output (mktemp ./lens.XXXXXXXX)
or exit 1
if "$baker" --qt6 -o "$output" lens.frag; and test -s "$output"
    mv -f -- "$output" lens.frag.qsb; or exit 1
    printf \'%s\\n\' \'var shader = true\' > Build.js; or exit 1
    echo \'Kyrina · shader ready\'
else
    rm -f -- "$output"
    exit 1
end
' > "$kyrina_stage/bake.fish"; or exit 1
printf '%s' '#!/usr/bin/env fish
# Offline diagnostics. This never starts an installation or a compositor.
cd (status dirname); or exit 1
set -l result 0
for exe in qs python3 kitty fish pacman
    if type -q "$exe"
        echo OK "$exe"
    else
        echo "MISSING $exe"
        set result 1
    end
end
if type -q qs
    qs --version
end
set -l formatter /usr/lib/qt6/bin/qmlformat
if test -x "$formatter"
    for component in *.qml
        "$formatter" "$component" >/dev/null; or exit 1
    end
    echo \'QML syntax OK. Runtime imports and live compositor behavior still need testing.\'
else
    echo \'SKIP qmlformat not found\'
end
if type -q python3
    python3 -I -B -c \'import ast,pathlib; [ast.parse(p.read_text(encoding="utf-8"),filename=str(p)) for p in pathlib.Path(".").glob("*.py")]\'; or exit 1
    python3 -I -B inventory.py git mesa fish linux-firmware; or exit 1
    if set -q NIRI_SOCKET; and test -S "$NIRI_SOCKET"
        python3 -I -B -c \'import json, socket, os
with socket.socket(socket.AF_UNIX) as s:
    s.settimeout(3)
    s.connect(os.environ["NIRI_SOCKET"])
    s.sendall((json.dumps("Workspaces")+chr(10)).encode())
    reply=json.loads(s.makefile("rb").readline(4194304))
    print("Niri IPC OK", len(reply["Ok"]["Workspaces"]), "workspaces")\'
        or exit 1
    else if set -q HYPRLAND_INSTANCE_SIGNATURE
        echo \'Hyprland environment detected\'
    else
        echo \'No live Niri/Hyprland connection detected\'
    end
end
if type -q node
    node tests.cjs; or exit 1
else
    echo \'SKIP optional JavaScript and Fish command tests. Requires nodejs.\'
end
fish --no-config bake.fish; or exit 1
exit $result
' > "$kyrina_stage/check.fish"; or exit 1
# Kyrina Fastfetch and brand assets. Kept in the extracted source tree as well.
printf '%s' '$[1]      ╭─────────────╮
$[1]  ╭───╯ $[2]██╗  ██╗$[1] ╰───╮
$[1]  │     $[2]██║ ██╔╝$[1]     │
$[1]  │     $[2]█████╔╝ $[1]     │
$[1]  │     $[2]██╔═██╗ $[1]     │
$[1]  ╰───╮ $[2]██║  ██╗ $[1]╭───╯
$[1]      ╰─────────────╯
$[3]          K Y R I N A
$[4]         SHELL  0.5.2
' > "$kyrina_stage/kyrina-logo.ansi"; or exit 1
printf '%s' '{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "kitty-direct",
    "source": "$HOME/.local/share/kyrina/kyrina-fastfetch.png",
    "width": 17,
    "height": 9,
    "padding": {
      "left": 1,
      "right": 3,
      "top": 0
    }
  },
  "display": {
    "separator": "  ",
    "color": {
      "keys": "#C5B8FF",
      "title": "#8CDFFF"
    }
  },
  "modules": [
    "title",
    "separator",
    "os",
    "host",
    "kernel",
    "uptime",
    "packages",
    "shell",
    "terminal",
    "wm",
    "cpu",
    "gpu",
    "memory",
    "disk",
    "break",
    "colors"
  ]
}
' > "$kyrina_stage/kyrina-glass.jsonc"; or exit 1
printf '%s' '{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file",
    "source": "$HOME/.local/share/kyrina/kyrina-logo.ansi",
    "padding": {
      "left": 1,
      "right": 3,
      "top": 0
    },
    "color": {
      "1": "#8E7AFF",
      "2": "#B4E9FF",
      "3": "#CCB4FF",
      "4": "#5FC9F2"
    }
  },
  "display": {
    "separator": "  ",
    "color": {
      "keys": "#C5B8FF",
      "title": "#8CDFFF"
    }
  },
  "modules": [
    "title",
    "separator",
    "os",
    "host",
    "kernel",
    "uptime",
    "packages",
    "shell",
    "terminal",
    "wm",
    "cpu",
    "gpu",
    "memory",
    "disk",
    "break",
    "colors"
  ]
}
' > "$kyrina_stage/kyrina-ascii.jsonc"; or exit 1
printf '%s' 'function kyrina-fetch --description "Kyrina branded Fastfetch"
    if not type -q fastfetch
        echo "Kyrina: install fastfetch first" >&2
        return 127
    end
    set -l config_root "$HOME/.config"
    if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
        set config_root "$XDG_CONFIG_HOME"
    end
    set -l fastfetch_root "$config_root/fastfetch"
    if set -q KITTY_WINDOW_ID; and test -f "$fastfetch_root/kyrina-glass.jsonc"
        command fastfetch --config "$fastfetch_root/kyrina-glass.jsonc"
    else
        command fastfetch --config "$fastfetch_root/kyrina-ascii.jsonc"
    end
end
' > "$kyrina_stage/kyrina-fetch.fish"; or exit 1
printf '%s' '#!/usr/bin/env fish
# Kyrina primary shell integration. Never changes the users login shell.
set -l root "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set root "$XDG_CONFIG_HOME"
end
set -l data "$HOME/.local/share/kyrina"
if set -q HYPRLAND_INSTANCE_SIGNATURE
    set -l helper "$data/configure-hyprland.py"
    if not test -f "$helper"
        echo "Kyrina: integration tool missing. Reinstall the updated Kyrina preview." >&2
        exit 1
    end
    python3 "$helper"; or exit 1
    read -l -P "Apply backed-up Kyrina startup and slide-top animations? [y/N] " answer < /dev/tty
    if contains -- "$answer" y Y yes YES
        python3 "$helper" --apply
    end
else if set -q NIRI_SOCKET
    set -l file "$root/niri/config.kdl"
    set -l helper "$data/switch-shell.py"
    if not test -f "$file"; or not test -f "$helper"
        echo "Kyrina: Niri config or startup helper missing." >&2
        exit 1
    end
    set -l command "spawn-at-startup \"python3\" \"$helper\""
    echo "Config: $file"
    read -l -P "Enable Kyrina autostart in Niri? [y/N] " answer < /dev/tty
    if contains -- "$answer" y Y yes YES
        if not grep -Fq "$helper" "$file"
            cp -p "$file" "$file.kyrina-backup-"(date +%Y%m%d%H%M%S); or exit 1
            echo "" >> "$file"
            echo "// Kyrina Shell autostart" >> "$file"
            echo "$command" >> "$file"
        end
        echo "Kyrina startup configured for Niri."
    end
else
    echo "Run this tool inside Hyprland or Niri." >&2
    exit 1
end
' > "$kyrina_stage/kyrina-primary.fish"; or exit 1
printf '%s' 'IyEvdXNyL2Jpbi9lbnYgcHl0aG9uMwoiIiJPYnNlcnZlIGN1cnJlbnQgZXh0ZXJuYWwgd2FsbHBhcGVyIHBhdGhzIGZvciBLeXJpbmEgcGFsZXR0ZSBleHRyYWN0aW9uLgoKU3VwcG9ydHMgc3d3dywgaHlwcnBhcGVyLCBzd2F5YmcgYW5kIFdheXBhcGVyLiBTdGRvdXQgaXMgbmV3bGluZS1kZWxpbWl0ZWQgSlNPTjsKbm8gUGlsbG93LCByb290IHByaXZpbGVnZXMgb3IgZXh0cmEgQXJjaCBwYWNrYWdlcyBhcmUgbmVlZGVkLgoiIiIKaW1wb3J0IGFyZ3BhcnNlCmltcG9ydCBjb25maWdwYXJzZXIKaW1wb3J0IGpzb24KaW1wb3J0IG9zCmZyb20gcGF0aGxpYiBpbXBvcnQgUGF0aAppbXBvcnQgcmUKaW1wb3J0IHNodXRpbAppbXBvcnQgc3VicHJvY2VzcwppbXBvcnQgc3lzCmltcG9ydCB0aW1lCgoKZGVmIHJ1bihhcmdzKToKICAgIGlmIG5vdCBzaHV0aWwud2hpY2goYXJnc1swXSk6CiAgICAgICAgcmV0dXJuICIiCiAgICB0cnk6CiAgICAgICAgcmV0dXJuIHN1YnByb2Nlc3MuY2hlY2tfb3V0cHV0KAogICAgICAgICAgICBhcmdzLCB0ZXh0PVRydWUsIHN0ZGVycj1zdWJwcm9jZXNzLkRFVk5VTEwsIHRpbWVvdXQ9MS4zCiAgICAgICAgKQogICAgZXhjZXB0IChPU0Vycm9yLCBzdWJwcm9jZXNzLlN1YnByb2Nlc3NFcnJvcik6CiAgICAgICAgcmV0dXJuICIiCgoKZGVmIHZhbGlkX2ltYWdlKHZhbHVlKToKICAgIGlmIG5vdCB2YWx1ZSBvciB2YWx1ZS5zdHJpcCgpLnN0YXJ0c3dpdGgoKCJjb2xvcjoiLCAiMHgiLCAiIyIpKToKICAgICAgICByZXR1cm4gTm9uZQogICAgY2FuZGlkYXRlID0gUGF0aCh2YWx1ZS5zdHJpcCgpLnN0cmlwKGNocigzOSkgKyBjaHIoMzQpKSkuZXhwYW5kdXNlcigpCiAgICB0cnk6CiAgICAgICAgY2FuZGlkYXRlID0gY2FuZGlkYXRlLnJlc29sdmUoc3RyaWN0PVRydWUpCiAgICAgICAgaWYgbm90IGNhbmRpZGF0ZS5pc19maWxlKCk6CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgaWYgY2FuZGlkYXRlLnN1ZmZpeC5sb3dlcigpIG5vdCBpbiB7CiAgICAgICAgICAgICIucG5nIiwgIi5qcGciLCAiLmpwZWciLCAiLndlYnAiLCAiLmJtcCIsICIuanhsIiwgIi5hdmlmIgogICAgICAgIH06CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgc3QgPSBjYW5kaWRhdGUuc3RhdCgpCiAgICAgICAgcmV0dXJuIHsidXJsIjogY2FuZGlkYXRlLmFzX3VyaSgpLCAibXRpbWUiOiBzdC5zdF9tdGltZV9uc30KICAgIGV4Y2VwdCBPU0Vycm9yOgogICAgICAgIHJldHVybiBOb25lCgoKZGVmIHBhcnNlX3N3d3cocmF3KToKICAgIHJlc3VsdCA9IHt9CiAgICBmb3IgbGluZSBpbiByYXcuc3BsaXRsaW5lcygpOgogICAgICAgIG1hdGNoID0gcmUuc2VhcmNoKHIiXGJpbWFnZTpccyooLispJCIsIGxpbmUsIHJlLklHTk9SRUNBU0UpCiAgICAgICAgaWYgbm90IG1hdGNoOgogICAgICAgICAgICBjb250aW51ZQogICAgICAgIGJlZm9yZSA9IGxpbmVbOm1hdGNoLnN0YXJ0KCldCiAgICAgICAgIyBzd3d3IHZlcnNpb25zIG1heSBwcmVmaXggdGhlIG91dHB1dCB3aXRoIGEgZGFlbW9uIG5hbWVzcGFjZS4KICAgICAgICBwYXJ0cyA9IFtwYXJ0LnN0cmlwKCkgZm9yIHBhcnQgaW4gYmVmb3JlLnNwbGl0KCI6IildCiAgICAgICAgb3V0cHV0ID0gbmV4dCgocCBmb3IgcCBpbiByZXZlcnNlZChwYXJ0cykgaWYgcmUubWF0Y2goCiAgICAgICAgICAgIHIiXltBLVphLXpdKyg/Oi1cZCt8LVtBLVphLXpdKy1cZCspJCIsIHAKICAgICAgICApKSwgcGFydHNbMF0pCiAgICAgICAgaW1hZ2UgPSB2YWxpZF9pbWFnZShtYXRjaC5ncm91cCgxKSkKICAgICAgICBpZiBpbWFnZToKICAgICAgICAgICAgcmVzdWx0W291dHB1dF0gPSBpbWFnZQogICAgcmV0dXJuIHJlc3VsdAoKCmRlZiBwYXJzZV9oeXBycGFwZXIocmF3KToKICAgIHJlc3VsdCA9IHt9CiAgICBmb3IgbGluZSBpbiByYXcuc3BsaXRsaW5lcygpOgogICAgICAgIGlmICI6IiBub3QgaW4gbGluZToKICAgICAgICAgICAgY29udGludWUKICAgICAgICBvdXRwdXQsIHZhbHVlID0gbGluZS5zcGxpdCgiOiIsIDEpCiAgICAgICAgaW1hZ2UgPSB2YWxpZF9pbWFnZSh2YWx1ZSkKICAgICAgICBpZiBpbWFnZToKICAgICAgICAgICAgcmVzdWx0W291dHB1dC5zdHJpcCgpXSA9IGltYWdlCiAgICByZXR1cm4gcmVzdWx0CgoKZGVmIHN3YXliZ19wcm9jZXNzZXMoKToKICAgIHJlc3VsdCA9IHt9CiAgICBwcm9jID0gUGF0aCgiL3Byb2MiKQogICAgdHJ5OgogICAgICAgIGVudHJpZXMgPSBsaXN0KHByb2MuaXRlcmRpcigpKQogICAgZXhjZXB0IE9TRXJyb3I6CiAgICAgICAgcmV0dXJuIHJlc3VsdAogICAgZm9yIGVudHJ5IGluIGVudHJpZXM6CiAgICAgICAgaWYgbm90IGVudHJ5Lm5hbWUuaXNkZWNpbWFsKCk6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgdHJ5OgogICAgICAgICAgICBpZiBlbnRyeS5zdGF0KCkuc3RfdWlkICE9IG9zLmdldHVpZCgpOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgYXJncyA9IFthcmcuZGVjb2RlKCJ1dGYtOCIsICJyZXBsYWNlIikgZm9yIGFyZyBpbgogICAgICAgICAgICAgICAgICAgIChlbnRyeSAvICJjbWRsaW5lIikucmVhZF9ieXRlcygpLnNwbGl0KGIiXDAiKSBpZiBhcmddCiAgICAgICAgICAgIGlmIG5vdCBhcmdzIG9yIFBhdGgoYXJnc1swXSkubmFtZSAhPSAic3dheWJnIjoKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIGltYWdlX3BhdGgsIG91dHB1dCA9ICIiLCAiZGVmYXVsdCIKICAgICAgICAgICAgZm9yIGksIGFyZyBpbiBlbnVtZXJhdGUoYXJnc1s6LTFdKToKICAgICAgICAgICAgICAgIGlmIGFyZyBpbiAoIi1pIiwgIi0taW1hZ2UiKToKICAgICAgICAgICAgICAgICAgICBpbWFnZV9wYXRoID0gYXJnc1tpICsgMV0KICAgICAgICAgICAgICAgIGVsaWYgYXJnIGluICgiLW8iLCAiLS1vdXRwdXQiKToKICAgICAgICAgICAgICAgICAgICBvdXRwdXQgPSBhcmdzW2kgKyAxXQogICAgICAgICAgICBpbWFnZSA9IHZhbGlkX2ltYWdlKGltYWdlX3BhdGgpCiAgICAgICAgICAgIGlmIGltYWdlOgogICAgICAgICAgICAgICAgcmVzdWx0W291dHB1dF0gPSBpbWFnZQogICAgICAgIGV4Y2VwdCAoT1NFcnJvciwgUGVybWlzc2lvbkVycm9yLCBQcm9jZXNzTG9va3VwRXJyb3IpOgogICAgICAgICAgICBjb250aW51ZQogICAgcmV0dXJuIHJlc3VsdAoKCmRlZiB3YXlwYXBlcl9zYXZlZCgpOgogICAgY2ZnID0gUGF0aChvcy5lbnZpcm9uLmdldCgiWERHX0NPTkZJR19IT01FIiwgc3RyKFBhdGguaG9tZSgpIC8gIi5jb25maWciKSkpCiAgICB0YXJnZXQgPSBjZmcgLyAid2F5cGFwZXIiIC8gImNvbmZpZy5pbmkiCiAgICBpZiBub3QgdGFyZ2V0LmlzX2ZpbGUoKToKICAgICAgICByZXR1cm4ge30KICAgIHBhcnNlciA9IGNvbmZpZ3BhcnNlci5Db25maWdQYXJzZXIoKQogICAgdHJ5OgogICAgICAgIHBhcnNlci5yZWFkKHRhcmdldCkKICAgICAgICBpbWFnZSA9IHZhbGlkX2ltYWdlKHBhcnNlci5nZXQoIlNldHRpbmdzIiwgIndhbGxwYXBlciIsIGZhbGxiYWNrPSIiKSkKICAgICAgICBpZiBpbWFnZToKICAgICAgICAgICAgcmV0dXJuIHsiZGVmYXVsdCI6IGltYWdlfQogICAgZXhjZXB0IChPU0Vycm9yLCBWYWx1ZUVycm9yLCBjb25maWdwYXJzZXIuRXJyb3IpOgogICAgICAgIHBhc3MKICAgIHJldHVybiB7fQoKCmRlZiBkZXRlY3QoKToKICAgIGZvciBzb3VyY2UgaW4gKAogICAgICAgIGxhbWJkYTogcGFyc2Vfc3d3dyhydW4oWyJzd3d3IiwgInF1ZXJ5IiwgIi1hIl0pIG9yIHJ1bihbInN3d3ciLCAicXVlcnkiXSkpLAogICAgICAgIGxhbWJkYTogcGFyc2VfaHlwcnBhcGVyKHJ1bihbImh5cHJjdGwiLCAiaHlwcnBhcGVyIiwgImxpc3RhY3RpdmUiXSkpLAogICAgICAgIHN3YXliZ19wcm9jZXNzZXMsCiAgICAgICAgd2F5cGFwZXJfc2F2ZWQsCiAgICApOgogICAgICAgIHJlc3VsdCA9IHNvdXJjZSgpCiAgICAgICAgaWYgcmVzdWx0OgogICAgICAgICAgICByZXR1cm4gcmVzdWx0CiAgICByZXR1cm4ge30KCgpkZWYgbWFpbigpOgogICAgcGFyc2VyID0gYXJncGFyc2UuQXJndW1lbnRQYXJzZXIoZGVzY3JpcHRpb249X19kb2NfXykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoIi0tb25jZSIsIGFjdGlvbj0ic3RvcmVfdHJ1ZSIsIGhlbHA9InByaW50IG9uZSBKU09OIHNuYXBzaG90IikKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoIi0taW50ZXJ2YWwiLCB0eXBlPWZsb2F0LCBkZWZhdWx0PTMuMCkKICAgIG9wdHMgPSBwYXJzZXIucGFyc2VfYXJncygpCiAgICBwcmV2aW91cyA9IE5vbmUKICAgIHdoaWxlIFRydWU6CiAgICAgICAgY3VycmVudCA9IGRldGVjdCgpCiAgICAgICAgZW5jb2RlZCA9IGpzb24uZHVtcHMoeyJ3YWxscGFwZXJzIjogY3VycmVudH0sIGVuc3VyZV9hc2NpaT1GYWxzZSkKICAgICAgICBpZiBlbmNvZGVkICE9IHByZXZpb3VzOgogICAgICAgICAgICBwcmludChlbmNvZGVkLCBmbHVzaD1UcnVlKQogICAgICAgICAgICBwcmV2aW91cyA9IGVuY29kZWQKICAgICAgICBpZiBvcHRzLm9uY2U6CiAgICAgICAgICAgIGJyZWFrCiAgICAgICAgdGltZS5zbGVlcChtYXgoMS4wLCBvcHRzLmludGVydmFsKSkKICAgIHJldHVybiAwCgoKaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoKICAgIHN5cy5leGl0KG1haW4oKSkK' | base64 -d > "$kyrina_stage/wallpaper-watch.py"; or exit 1
printf '%s' '# Kyrina Fastfetch auto greeting. Disable with: set -Ux KYRINA_NO_FASTFETCH 1
# Does not modify config.fish or an existing fish_greeting function.
if status is-interactive; and type -q fastfetch; and not set -q KYRINA_NO_FASTFETCH
    if not set -q KYRINA_FASTFETCH_SEEN
        set -gx KYRINA_FASTFETCH_SEEN 1
        kyrina-fetch
    end
end
' > "$kyrina_stage/kyrina-auto.fish"; or exit 1
printf '%s' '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
6LD9F1SYOUWF02KwAAAAAElFTkSuQmCC' | base64 -d > "$kyrina_stage/kyrina-fastfetch.png"; or exit 1
if test -f /usr/share/licenses/spdx/GPL-3.0-only.txt
    cp /usr/share/licenses/spdx/GPL-3.0-only.txt "$kyrina_stage/LICENSE"; or exit 1
end
if test "$mode" = --check
    fish --no-config "$kyrina_stage/check.fish"
    exit $status
end
if test "$mode" != --extract
    fish --no-config "$kyrina_stage/bake.fish"; or echo 'Kyrina · using lightweight glass.' >&2
    mkdir -p -- "$HOME/Pictures/Wallpapers"; or exit 1
end
if test -n "$target"
    mv -Tn -- "$kyrina_stage" "$target"; or exit 1
    if test -d "$kyrina_stage"
        echo "Target exists: $target" >&2
        exit 1
    end
    set -e kyrina_stage
    echo "$target"
    if test "$mode" = --install
        # Install separate branded Fastfetch presets and Fish autostart hook.
        set -l kyrina_data "$HOME/.local/share/kyrina"
        set -l kyrina_config "$HOME/.config"
        if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
            set kyrina_config "$XDG_CONFIG_HOME"
        end
        set -l ff_dir "$kyrina_config/fastfetch"
        set -l fish_dir "$kyrina_config/fish"
        mkdir -p -- "$kyrina_data" "$ff_dir" "$fish_dir/conf.d" "$fish_dir/functions"; or exit 1
        for asset in kyrina-fastfetch.png kyrina-logo.ansi
            if not test -e "$kyrina_data/$asset"
                cp -- "$target/$asset" "$kyrina_data/$asset"; or exit 1
            end
        end
        # Fastfetch JSON does not expand $HOME in logo.source reliably.
        # Resolve the path explicitly, then atomically replace only Kyrina presets.
        for asset in kyrina-glass.jsonc kyrina-ascii.jsonc
            set -l temporary (mktemp "$ff_dir/.kyrina.XXXXXXXX"); or exit 1
            python3 -c 'import json,sys,pathlib
source=json.load(open(sys.argv[1],encoding="utf-8"))
source["logo"]["source"]=str(pathlib.Path(sys.argv[3]).expanduser().resolve()/("kyrina-fastfetch.png" if "glass" in sys.argv[1] else "kyrina-logo.ansi"))
with open(sys.argv[2],"w",encoding="utf-8") as output: json.dump(source,output,indent=2)
' "$target/$asset" "$temporary" "$kyrina_data"
            or begin
                rm -f "$temporary"
                exit 1
            end
            mv -f -- "$temporary" "$ff_dir/$asset"; or exit 1
        end
        if not test -e "$ff_dir/config.jsonc"
            cp -- "$target/kyrina-ascii.jsonc" "$ff_dir/config.jsonc"; or exit 1
        end
        cp -- "$target/kyrina-fetch.fish" "$fish_dir/functions/kyrina-fetch.fish"; or exit 1
        cp -- "$target/kyrina-auto.fish" "$fish_dir/conf.d/kyrina-fastfetch.fish"; or exit 1
        cp -- "$target/kyrina-primary.fish" "$kyrina_data/kyrina-primary.fish"; or exit 1
        # Activate Kyrina branding, back up old Caelestia-only Fastfetch settings.
        # Never remove unrelated Fish functions or other system applications.
        set -l fastfetch_helper "$kyrina_data/activate-fastfetch.py"
        curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/activate-fastfetch.py -o "$fastfetch_helper"
        or begin
            echo "Kyrina: unable to download the Fastfetch migration helper." >&2
            exit 1
        end
        python3 "$fastfetch_helper" --apply --shell-dir "$target"
        or begin
            echo "Kyrina: Fastfetch activation failed; inspect backups and diagnostics." >&2
            exit 1
        end
        # Install the guarded shell switcher first.
        set -l handover "$kyrina_data/switch-shell.py"
        curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/switch-shell.py -o "$handover"
        or begin
            echo "Kyrina: startup helper unavailable; preserving existing autostart." >&2
            set handover ""
        end
        # Hyprland >=0.55 uses hyprland.lua, older systems use hyprland.conf.
        # The helper handles both and generates backed-up slide-top animation rules.
        if set -q HYPRLAND_INSTANCE_SIGNATURE
            set -l hypr_helper "$kyrina_data/configure-hyprland.py"
            curl -fsSL https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/scripts/configure-hyprland.py -o "$hypr_helper"
            or begin
                echo "Kyrina: unable to download Hyprland integration; existing config preserved." >&2
                set hypr_helper ""
            end
            if test -n "$handover"; and test -n "$hypr_helper"
                read -l -P "Enable Kyrina autostart and slide-top Hyprland animations? [y/N] " yn < /dev/tty
                if contains -- "$yn" y Y yes YES
                    python3 "$hypr_helper" --apply
                    or echo "Kyrina: Hyprland integration failed; inspect the printed error." >&2
                end
            end
        else if set -q NIRI_SOCKET
            set -l niri "$kyrina_config/niri/config.kdl"
            if test -n "$handover"; and test -f "$niri"
                read -l -P "Enable Kyrina autostart in Niri? [y/N] " yn < /dev/tty
                if contains -- "$yn" y Y yes YES
                    set -l runline "spawn-at-startup \"python3\" \"$handover\""
                    if not grep -Fq "$handover" "$niri"
                        cp -p "$niri" "$niri.kyrina-backup-"(date +%Y%m%d%H%M%S); or exit 1
                        printf '\n// Kyrina primary shell\n%s\n' "$runline" >> "$niri"
                    end
                end
            end
        end
        # Install a periodic notification-only update checker. No silent upgrades.
        if type -q curl; and type -q systemctl
            set -l update_root https://raw.githubusercontent.com/kr51kr/kyrina-shell/main/updates
            set -l units "$kyrina_config/systemd/user"
            mkdir -p "$units"; or exit 1
            for name in update-check.fish update-apply.fish
                curl -fsSL "$update_root/$name" -o "$kyrina_data/$name"
                or echo "Could not download optional updater: $name"
            end
            for name in kyrina-update-check.service kyrina-update-check.timer
                curl -fsSL "$update_root/$name" -o "$units/$name"
                or echo "Could not download optional unit: $name"
            end
            if test -s "$kyrina_data/update-check.fish"; and test -s "$units/kyrina-update-check.timer"
                read -l -P "Enable update notifications every 6 hours? [y/N] " yn < /dev/tty
                if contains -- "$yn" y Y yes YES
                    systemctl --user daemon-reload
                    systemctl --user enable --now kyrina-update-check.timer
                    or echo "Could not enable update timer; run systemctl --user status kyrina-update-check.timer"
                end
            end
        end
        echo 'Kyrina Fastfetch ready: kyrina-fetch (Fish). Automatic in new Fish sessions.'
        echo 'Disable: set -Ux KYRINA_NO_FASTFETCH 1'
        echo 'Запуск / Start · qs -c kyrina-052'
        # Avoid force-stopping unrelated processes. Existing panels can be stopped manually.
        if test "$with_deps" = true; and set -q WAYLAND_DISPLAY
            if set -q NIRI_SOCKET; or set -q HYPRLAND_INSTANCE_SIGNATURE
                echo 'Starting Kyrina in your Wayland session.'
                if test -f "$kyrina_data/switch-shell.py"
                    python3 "$kyrina_data/switch-shell.py"
                else
                    qs -c kyrina-052
                end
            end
        end
    end
    exit 0
end
echo 'Kyrina 0.5.2 · Ctrl+C to stop / Ctrl+C для остановки'
qs -p "$kyrina_stage/shell.qml"
exit $status
# End of Kyrina Shell 0.5.2