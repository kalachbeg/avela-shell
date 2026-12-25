import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "I18n.js" as T

// Pictures of the screen. The screen is held still first, then you draw a frame, click a window, or take all of it.
Scope {
    id: root
    readonly property string file: Quickshell.env("XDG_RUNTIME_DIR") + "/avela-shot.png"
    property string way: ""      // area, screen, window
    property var on: null        // the screen
    property var monitor: null
    property var windows: []     // [x, y, width, height] on this screen, the one in front first
    property int count: 0
    function start(how) {
        if (Ui.locked || grab.running || win.visible) return
        way = how; monitor = Hyprland.focusedMonitor; on = Windows.screen ?? Quickshell.screens[0]
        look.running = true
        grab.exec(["grim", "-l", "1", "-o", on.name, file])
    }
    readonly property real dots: still.implicitWidth / win.width || 1      // of the picture, for each point on the screen
    function keep(f) { const a = f ? cut(f.x, f.y, f.width, f.height, dots) : ""; win.visible = false; save(a) }
    function cut(x, y, w, h, k) { const r = v => Math.round(v * k); return `${r(w)}x${r(h)}+${r(x)}+${r(y)}` }
    function save(area) { Quickshell.execDetached([Prefs.folder + "/session/shot.sh", file, area, T.tr("Screenshots"), T.tr("Screenshot saved and copied"), T.tr("Open folder"), T.tr("Draw on it"), T.tr("The screenshot could not be saved")]) }
    // the windows on this screen; the title bar belongs to them
    Process {
        id: look; command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector { onStreamFinished: {
            let all = []; try { all = JSON.parse(text) } catch (e) {}
            const m = root.monitor, bar = Quickshell.env("AVELA_TITLEBAR") ? 36 : 0
            root.windows = !m ? [] : all.filter(w => w.mapped && !w.hidden && w.workspace.id === m.activeWorkspace?.id && w.monitor === m.id).sort((a, b) => a.focusHistoryID - b.focusHistoryID).map(w => {
                const up = w.fullscreen === 2 ? 0 : bar, x = Math.max(0, w.at[0] - m.x), y = Math.max(0, w.at[1] - m.y - up)
                return [x, y, Math.min(root.on.width, w.at[0] - m.x + w.size[0]) - x, Math.min(root.on.height, w.at[1] - m.y + w.size[1]) - y] })
        } }
        onExited: root.ready()
    }
    Process { id: grab; property bool good: false; onExited: code => { good = code === 0; if (!good) { root.way = ""; Quickshell.execDetached(["notify-send", "-a", "Avela", "-i", "dialog-error", T.tr("The screenshot could not be saved")]) } root.ready() } }
    function ready() {
        if (grab.running || look.running || !grab.good || !way) return
        const how = way, w = windows[0]; way = ""; grab.good = false; count++
        if (how === "area") { Ui.close(); area.reset(); win.visible = true; keys.forceActiveFocus() }
        else save(how === "window" && w ? cut(w[0], w[1], w[2], w[3], monitor?.scale ?? 1) : "")
    }

    PanelWindow {
        id: win
        visible: false; screen: root.on ?? Quickshell.screens[0]
        WlrLayershell.namespace: "avela-shot"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        Connections { target: Ui; function onLockedChanged() { if (Ui.locked) win.visible = false } }
        Item { id: keys; focus: true; Keys.onEscapePressed: win.visible = false; Keys.onReturnPressed: root.keep(); Keys.onEnterPressed: root.keep() }
        Image { id: still; anchors.fill: parent; cache: false; source: win.visible ? "file://" + root.file + "?" + root.count : "" }
        MouseArea {
            id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.CrossCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
            property point from
            property bool drawing: false
            property bool moved: false
            readonly property var under: moved && !drawing ? root.windows.find(w => mouseX >= w[0] && mouseY >= w[1] && mouseX < w[0] + w[2] && mouseY < w[1] + w[3]) ?? null : null
            readonly property rect frame: {
                if (drawing) { const x = Math.max(0, Math.min(from.x, mouseX)), y = Math.max(0, Math.min(from.y, mouseY)); return Qt.rect(x, y, Math.min(width, Math.max(from.x, mouseX)) - x, Math.min(height, Math.max(from.y, mouseY)) - y) }
                return under ? Qt.rect(under[0], under[1], under[2], under[3]) : Qt.rect(0, 0, 0, 0)
            }
            function reset() { drawing = false; moved = false }
            onPressed: e => { if (e.button === Qt.RightButton) win.visible = false; else from = Qt.point(e.x, e.y) }
            onPositionChanged: e => { moved = true; if (pressed && !drawing && Math.abs(e.x - from.x) + Math.abs(e.y - from.y) > 6) drawing = true }
            onReleased: e => {
                if (e.button === Qt.RightButton || !win.visible) return
                if (drawing && (frame.width < 4 || frame.height < 4)) reset(); else root.keep(framed ? frame : null)
            }
            readonly property bool framed: frame.width > 0 && frame.height > 0
            component Shade: Rectangle { color: "#7a000000" }      // around the frame
            Shade { width: parent.width; height: area.framed ? area.frame.y : parent.height }
            Shade { visible: area.framed; y: area.frame.y + area.frame.height; width: parent.width; height: parent.height - y }
            Shade { visible: area.framed; y: area.frame.y; width: area.frame.x; height: area.frame.height }
            Shade { visible: area.framed; x: area.frame.x + area.frame.width; y: area.frame.y; width: parent.width - x; height: area.frame.height }
            Rectangle { visible: area.framed; x: area.frame.x - 2; y: area.frame.y - 2; width: area.frame.width + 4; height: area.frame.height + 4; color: "transparent"; radius: 3; border { width: 2; color: Theme.accent } }
            Rectangle {
                visible: area.drawing; radius: 11; width: size.implicitWidth + 20; height: 22; color: Theme.base
                x: Math.max(6, Math.min(parent.width - width - 6, area.frame.x + area.frame.width - width)); y: area.frame.y + area.frame.height + 30 < parent.height ? area.frame.y + area.frame.height + 8 : area.frame.y + area.frame.height - 30
                Text { id: size; anchors.centerIn: parent; text: Math.round(area.frame.width * root.dots) + " × " + Math.round(area.frame.height * root.dots); color: Theme.ink; font.pixelSize: 11; font.features: { "tnum": 1 } }
            }
        }
        Surface {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 44 } width: help.implicitWidth + 36; height: 56; visible: opacity > 0; opacity: area.drawing ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 120 } }
            MouseArea { anchors.fill: parent; hoverEnabled: true }
            Row {
                id: help; anchors.centerIn: parent; spacing: 14
                Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: "camera-photo-symbolic" }
                Text { anchors.verticalCenter: parent.verticalCenter; text: T.tr("Draw a frame or click a window"); color: Theme.ink; font.pixelSize: 13 }
                SetPill { anchors.verticalCenter: parent.verticalCenter; text: T.tr("Whole screen"); activeFocusOnTab: false; onHit: root.keep() }
                SetPill { anchors.verticalCenter: parent.verticalCenter; text: T.tr("Cancel"); activeFocusOnTab: false; onHit: win.visible = false }
            }
        }
    }

    GlobalShortcut { appid: "avela"; name: "shot"; description: "Picture of a part of the screen"; onPressed: root.start("area") }
    GlobalShortcut { appid: "avela"; name: "shot-screen"; description: "Picture of the whole screen"; onPressed: root.start("screen") }
    GlobalShortcut { appid: "avela"; name: "shot-window"; description: "Picture of the window in front"; onPressed: root.start("window") }
}
