const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const root = path.resolve(__dirname, "..");
const read = file => fs.readFileSync(path.join(root, "src", file), "utf8");

const atlas = read("Atlas.qml");
assert.match(atlas, /active:Boolean\(slotItem\.modelData\.floating \?\? false\)/);
assert.match(atlas, /active:Boolean\(slotItem\.modelData\.focused \?\? false\)/);

const cal = read("CalendarBox.qml");
assert.match(cal, /clockNow:new Date\(\)/);
assert.match(cal, /clockNow\.getFullYear\(\)/);
assert.doesNotMatch(cal, /\b20(?:22|23|24|25|26|27)\b/);

const wm = read("Wm.qml");
assert.match(wm, /last==="kitty"/);
assert.match(wm, /perform\("focus",next\.id\)/);

const dock = read("Dock.qml");
assert.match(dock, /if\(icon\.modelData\.windows\?\.length\)Wm\.cycle/);
assert.match(dock, /Desk\.runApp\(icon\.modelData\.app,true\)/);
assert.match(dock, /wrapMode:Text\.NoWrap/);

const bridge = read("HyprBridge.qml");
assert.match(bridge, /Hyprland\.usingLua/);
assert.match(bridge, /hl\.dsp\.focus/);
assert.match(bridge, /delayedFocus\.restart\(\)/);
assert.match(bridge, /focused:Boolean\(w\.activated \?\? false\)/);

const desk = read("Desk.qml");
assert.match(desk, /function runApp\(entry, forceNew\)/);
assert.match(desk, /Wm\.cycle\(matches\)/);

const tip = read("Btn.qml");
assert.match(tip, /wrapMode:Text\.NoWrap/);

const overlay = read("Overlay.qml");
assert.match(overlay, /transform:Translate/);
assert.match(overlay, /sheetSlide\.y=-46/);
assert.match(overlay, /width:sheet\.width\/ratio/);

const bar = read("Bar.qml");
assert.match(bar, /columns:bar\.vertical\?1:-1/);
assert.match(bar, /rows:bar\.vertical\?-1:1/);
assert.match(bar, /id:barEntrance/);
assert.match(bar, /id:railSlide/);

const backdrop = read("Backdrop.qml");
assert.match(backdrop, /Desk\.externalWallpaper/);

assert.match(desk, /id: wallpaperWatcher/);
assert.match(desk, /root\.p\.wallpaper===4/);
assert.match(desk, /id: quant/);
assert.match(desk, /readonly property color accent: useWallpaperPalette/);
assert.match(desk, /readonly property color bg: useWallpaperPalette/);

assert.match(overlay, /property bool activeHere:false/);
assert.match(overlay, /function syncVisibility\(/);
assert.doesNotMatch(overlay, /readonly property bool activeHere:Desk\.owner===screen/);

for(const page of ["Studio.qml","QuickSetup.qml","GlassSettings.qml","SessionSettings.qml"]){
    const qml = read(page);
    assert.match(qml, /kyrina-fastfetch\.png/);
    assert.doesNotMatch(qml, /glyph:"star"/);
}
assert.match(dock, /id:dockEntrance/);

const glyph = read("Glyph.qml");
assert.match(glyph, /property string glyph:"kyrina"/);
assert.match(glyph, /Qt\.resolvedUrl\("kyrina-fastfetch\.png"\)/);
assert.doesNotMatch(glyph, /property string glyph:"star"/);

const logo = fs.readFileSync(path.join(root, "assets", "kyrina-logo.png"));
assert.ok(logo.subarray(0,8).equals(Buffer.from([137,80,78,71,13,10,26,10])));
assert.ok(logo.length > 1000);

console.log("QML regression contract checks passed (static only).");
