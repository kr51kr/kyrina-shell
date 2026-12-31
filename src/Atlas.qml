import QtQuick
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
