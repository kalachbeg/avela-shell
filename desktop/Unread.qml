pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// How much waits in a program, for the tray and the dock. Some programs only send a picture to the tray, with the number painted into it.
// They get the sign of the bar and the number beside it, but only while the number is known from elsewhere; else their own picture stays, so that nothing is missed.
Singleton {
    id: root
    // how the item's id begins, our sign, the desktop files, and whether the number stands at the end of the tooltip instead of being told to docks
    readonly property var known: [
        { id: "Teams for Linux_status_icon", sign: "avela-tray-teams", apps: ["com.github.IsmaelMartinez.teams_for_linux", "teams-for-linux"], tip: true },
        { id: "ZapZap", sign: "avela-tray-whatsapp", apps: ["com.rtosta.zapzap", "zapzap"] }]
    // in the first line: "Microsoft Teams (3)", and without a number nothing waits. -1: it says something else, or nothing
    function inTip(item) {
        const t = String(item.tooltipTitle ?? "").split("\n")[0].trim(), m = /\((\d+)\+?\)$/.exec(t)
        return m ? Number(m[1]) : t === "" || /\d|\(/.test(t) ? -1 : 0
    }
    // { sign, count } for an item of the tray, or null: its own picture
    function of(item) {
        const k = known.find(k => String(item.id).startsWith(k.id)); if (!k) return null
        const n = k.tip ? inTip(item) : k.apps.reduce((n, a) => Hotkeys.badges[a] ?? n, -1)
        return n < 0 ? null : { sign: k.sign, count: n }
    }
    function inApp(id) {
        if (Hotkeys.badges[id] > 0) return Hotkeys.badges[id]
        const k = known.find(k => k.tip && k.apps.includes(id)), item = k ? SystemTray.items.values.find(i => String(i.id).startsWith(k.id)) : null
        return item ? Math.max(0, inTip(item)) : 0
    }
}
