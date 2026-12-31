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
    property string glyph:"kyrina"
    property color ink:Desk.fg
    property int px:19
    width:px; height:px
    sourceSize.width:px*2; sourceSize.height:px*2
    source:glyph==="kyrina" ? Qt.resolvedUrl("kyrina-fastfetch.png") : Icons.url(glyph,ink.toString())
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
printf '%s' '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' | base64 -d > "$kyrina_stage/kyrina-fastfetch.png"; or exit 1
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