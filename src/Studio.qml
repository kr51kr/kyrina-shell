import QtQuick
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
