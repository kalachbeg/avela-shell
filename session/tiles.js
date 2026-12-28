// The windows arrange themselves, run by KWin itself (session/tiles.sh loads it): nobody waits in the background for it.
// halves: every new window takes half of the last one. main: the first is large, the others stand beside it.
// Dialogs, windows of a fixed size, and those you maximise, minimise or let float keep out of it. Dragging one onto another swaps them; pulling an edge moves the border between them.
const kind = "halves", gap = 10;      // tiles.sh puts in what was chosen
const groups = new Map();      // screen and desktop -> { list, cuts }: the windows in their order, and where each cut lies, 0 to 1
const floats = new Set(), known = new Map(), seats = new Map();      // known: id -> the key of its group, or ""; seats: where it sat before it was put away
let dragged = null, began = null;      // the window in the hand, and how large it was when it was taken

function id(w) { return String(w.internalId); }
function fits(w) { return w.normalWindow && !w.transient && !w.modal && !w.skipTaskbar && w.resizeable && w.moveable && !w.deleted; }
function key(w) { return w.output && w.desktops.length === 1 ? w.output.name + "\n" + w.desktops[0].id : ""; }
function takesPart(w) { return fits(w) && !w.minimized && !w.fullScreen && w.maximizeMode === 0 && !floats.has(id(w)) && key(w) !== ""; }
function group(k) { if (!groups.has(k)) groups.set(k, { list: [], cuts: [] }); return groups.get(k); }
function box(x, y, width, height) { return { x: x, y: y, width: width, height: height }; }

// the place of each window, and for every cut: its room, whether it stands upright, and where it lies
function plan(g, room) {
    const n = g.list.length, places = [], cuts = [];
    if (kind === "main" && n > 1) {
        const at = g.cuts[0] || .55, upright = room.width >= room.height, w = Math.round(room.width * at), h = Math.round(room.height * at);
        cuts.push({ room: room, upright: upright });
        places.push(upright ? box(room.x, room.y, w, room.height) : box(room.x, room.y, room.width, h));
        const rest = upright ? box(room.x + w, room.y, room.width - w, room.height) : box(room.x, room.y + h, room.width, room.height - h);
        for (let i = 0; i < n - 1; i++) {
            const from = i / (n - 1), to = (i + 1) / (n - 1), a = Math.round((upright ? rest.height : rest.width) * from), b = Math.round((upright ? rest.height : rest.width) * to);
            places.push(upright ? box(rest.x, rest.y + a, rest.width, b - a) : box(rest.x + a, rest.y, b - a, rest.height));
        }
        return { places: places, cuts: cuts };
    }
    let r = room;
    for (let i = 0; i < n; i++) {
        if (i === n - 1) { places.push(r); break; }
        const upright = r.width >= r.height, at = g.cuts[i] || .5, w = Math.round(r.width * at), h = Math.round(r.height * at);
        cuts.push({ room: r, upright: upright });
        places.push(upright ? box(r.x, r.y, w, r.height) : box(r.x, r.y, r.width, h));
        r = upright ? box(r.x + w, r.y, r.width - w, r.height) : box(r.x, r.y + h, r.width, r.height - h);
    }
    return { places: places, cuts: cuts };
}
function room(w) { const a = workspace.clientArea(KWin.PlacementArea, w.output, w.desktops[0]), half = gap / 2; return box(a.x + half, a.y + half, a.width - gap, a.height - gap); }
function arrange(k) {
    const g = groups.get(k); if (!g) return;
    if (!g.list.length) { groups.delete(k); return; }
    const p = plan(g, room(g.list[0])).places, half = gap / 2;
    g.list.forEach((w, i) => {
        if (w === dragged) return;
        const r = p[i], to = box(Math.round(r.x + half), Math.round(r.y + half), Math.round(r.width - gap), Math.round(r.height - gap)), now = w.frameGeometry;
        if (now.x !== to.x || now.y !== to.y || now.width !== to.width || now.height !== to.height) w.frameGeometry = to;
    });
}
// the window belongs somewhere else now, or nowhere
function sort(w) {
    const i = id(w), old = known.get(i) || "", now = takesPart(w) ? key(w) : "";
    if (old === now) { if (now) arrange(now); return; }
    if (old) { const g = groups.get(old); if (g) { seats.set(i, [old, g.list.indexOf(w)]); g.list = g.list.filter(x => x !== w); arrange(old); } }
    known.set(i, now);
    if (now) { const g = group(now), seat = seats.get(i); g.list.splice(seat && seat[0] === now ? seat[1] : g.list.length, 0, w); arrange(now); }
    later();
}
function dropped(w) {
    const size = began; dragged = began = null;
    const k = known.get(id(w)); if (!k || k !== key(w)) { sort(w); return; }
    const g = groups.get(k), n = g.list.indexOf(w), p = plan(g, room(w)), half = gap / 2, r = p.places[n], is = w.frameGeometry;
    const was = box(r.x + half, r.y + half, r.width - gap, r.height - gap);
    if (size && Math.abs(is.width - size.width) < 2 && Math.abs(is.height - size.height) < 2) {      // moved, maybe from another screen where it had another size: it changes places with the one under the pointer
        const c = workspace.cursorPos, to = p.places.findIndex(q => c.x >= q.x && c.x < q.x + q.width && c.y >= q.y && c.y < q.y + q.height);
        if (to >= 0 && to !== n) { g.list[n] = g.list[to]; g.list[to] = w; }
    } else {      // an edge was pulled: the cut there follows
        const pulled = [];
        if (Math.abs(is.x - was.x) > 1) pulled.push([true, r.x, is.x - half]);
        if (Math.abs(is.x + is.width - was.x - was.width) > 1) pulled.push([true, r.x + r.width, is.x + is.width + half]);
        if (Math.abs(is.y - was.y) > 1) pulled.push([false, r.y, is.y - half]);
        if (Math.abs(is.y + is.height - was.y - was.height) > 1) pulled.push([false, r.y + r.height, is.y + is.height + half]);
        for (const [upright, from, to] of pulled) p.cuts.forEach((c, i) => {
            const start = upright ? c.room.x : c.room.y, long = upright ? c.room.width : c.room.height, first = p.places[i];
            if (c.upright === upright && Math.abs((upright ? first.x + first.width : first.y + first.height) - from) < 2) g.cuts[i] = Math.max(.15, Math.min(.85, (to - start) / long));
        });
    }
    arrange(k);
}
function added(w) {
    if (!fits(w) || known.has(id(w))) return;
    known.set(id(w), "");
    const again = () => sort(w);
    for (const s of ["minimizedChanged", "fullScreenChanged", "maximizedChanged", "desktopsChanged", "outputChanged"]) w[s].connect(again);
    w.interactiveMoveResizeStarted.connect(() => { dragged = w; began = { width: w.frameGeometry.width, height: w.frameGeometry.height }; });
    w.interactiveMoveResizeFinished.connect(() => dropped(w));
    if (w.maximizeMode !== 0) w.setMaximize(false, false);      // many programs open as large as they were left
    sort(w);
}
function removed(w) {
    const i = id(w), k = known.get(i); known.delete(i); floats.delete(i); seats.delete(i); if (dragged === w) dragged = null;
    if (k) { const g = groups.get(k); if (g) { g.list = g.list.filter(x => x !== w); g.cuts.length = Math.min(g.cuts.length, Math.max(0, g.list.length - 1)); arrange(k); } }
    later();
}
function all() { for (const k of Array.from(groups.keys())) arrange(k); }

// the bar and the dock make way and come back a moment after a window did something: look again then
const soon = new QTimer(), settled = new QTimer();
soon.singleShot = settled.singleShot = true; soon.interval = 350; settled.interval = 1200;
soon.timeout.connect(all); settled.timeout.connect(all);
function later() { soon.start(); settled.start(); }

workspace.windowList().forEach(added);
workspace.windowAdded.connect(added);
workspace.windowRemoved.connect(removed);
workspace.windowActivated.connect(later);      // what lies right already is not touched
workspace.virtualScreenGeometryChanged.connect(later);
registerShortcut("avela_float", "Avela: let this window float, or take it back", "Meta+Shift+Space", () => {
    const w = workspace.activeWindow; if (!w || !fits(w)) return;
    if (floats.delete(id(w))) { if (w.maximizeMode !== 0) w.setMaximize(false, false); } else floats.add(id(w));
    sort(w);
});
