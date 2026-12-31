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
assert.match(cal, /cal\.clockNow\.getFullYear\(\)/);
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

console.log("QML regression contract checks passed (static only).");
