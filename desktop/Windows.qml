pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// The only file that talks to the window manager. Another one can be supported by replacing it.
Singleton {
    id: root
    readonly property var desktops: Hyprland.workspaces.values.filter(w => w.id > 0).sort((a, b) => a.id - b.id)
    readonly property var desktop: Hyprland.focusedWorkspace
    readonly property var active: Hyprland.activeToplevel
    // [{ appId, active, window }], one per window
    readonly property var list: Hyprland.toplevels.values.filter(t => t.wayland).map(t => ({ appId: t.wayland.appId.replace(/\.desktop$/, ""), active: t.activated && (t.workspace?.id ?? 0) > 0, window: t }))
    readonly property string activeName: { const id = active?.activated && (active.workspace?.id ?? 0) > 0 ? active.wayland?.appId ?? "" : ""; return id ? DesktopEntries.heuristicLookup(id)?.name ?? active.title ?? "" : "" }

    // most recently used first, also the ones that were put away
    property var used: []
    onActiveChanged: if (active) used = [active.address, ...used.filter(a => a !== active.address)]
    readonly property var recent: { const at = w => { const i = used.indexOf(w.window.address); return i < 0 ? 1000 + (w.window.lastIpcObject?.focusHistoryID ?? 1000) : i }; return list.slice().sort((a, b) => at(a) - at(b)) }
    readonly property var screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? null
    // Alt+Tab: the window manager keeps the keys and tells us here
    signal switching(int step)
    signal switched()
    GlobalShortcut { appid: "avela"; name: "next"; description: "Next window"; onPressed: root.switching(1) }
    GlobalShortcut { appid: "avela"; name: "previous"; description: "Previous window"; onPressed: root.switching(-1) }
    GlobalShortcut { appid: "avela"; name: "switch"; description: "Switch to the chosen window"; onPressed: root.switched(); onReleased: root.switched() }

    function send(lua) { Hyprland.dispatch(lua) }
    function filter(file) { Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { screen_shader = "${file}" } })`]) }
    function light(on) { send(`hl.dsp.dpms({ action = "${on ? "on" : "off"}" })`) }      // the screens
    function leave() { send("hl.dsp.exit()") }
    function goTo(w) { send(`hl.dsp.focus({ workspace = ${w.id} })`) }
    function step(d) { const i = desktops.indexOf(desktop) + d; if (i >= 0 && i < desktops.length) goTo(desktops[i]) }
    // a click: show the window, or put it away when it is already in front
    function click(w) {
        const at = `window = "address:0x${w.window.address}"`
        if (w.active) { send(`hl.dsp.window.move({ workspace = "special:minimized", follow = false, ${at} })`); return }
        show(w)
    }
    // the switcher holds the keyboard until it is gone, so the focus is asked for once more then
    property var wanted: null
    Connections { target: Hyprland; function onRawEvent(e) { if (e.name === "closelayer" && e.data === "avela-switcher" && root.wanted) { root.send(root.wanted); root.wanted = null } } }
    function show(w) {
        const at = `window = "address:0x${w.window.address}"`
        used = [w.window.address, ...used.filter(a => a !== w.window.address)]
        if ((w.window.workspace?.id ?? 1) < 0 && desktop) send(`hl.dsp.window.move({ workspace = ${desktop.id}, ${at} })`)
        send(`hl.dsp.window.alter_zorder({ mode = "top", ${at} })`)
        wanted = `hl.dsp.focus({ ${at} })`; send(wanted)
    }
    function close(w) { send(`hl.dsp.window.close({ window = "address:0x${w.window.address}" })`) }
}
