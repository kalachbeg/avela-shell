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
    readonly property string activeName: { const id = active?.activated && (active.workspace?.id ?? 0) > 0 ? active.wayland?.appId ?? "" : ""; return id ? DesktopEntries.heuristicLookup(id)?.name ?? active.title : "" }

    function send(lua) { Hyprland.dispatch(lua) }
    function filter(file) { Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { screen_shader = "${file}" } })`]) }
    function leave() { send("hl.dsp.exit()") }
    function goTo(w) { send(`hl.dsp.focus({ workspace = ${w.id} })`) }
    function step(d) { const i = desktops.indexOf(desktop) + d; if (i >= 0 && i < desktops.length) goTo(desktops[i]) }
    // a click: show the window, or put it away when it is already in front
    function click(w) {
        const at = `window = "address:0x${w.window.address}"`
        if (w.active) { send(`hl.dsp.window.move({ workspace = "special:minimized", follow = false, ${at} })`); return }
        if ((w.window.workspace?.id ?? 1) < 0 && desktop) send(`hl.dsp.window.move({ workspace = ${desktop.id}, ${at} })`)
        send(`hl.dsp.focus({ ${at} })`)
    }
    function close(w) { send(`hl.dsp.window.close({ window = "address:0x${w.window.address}" })`) }
}
