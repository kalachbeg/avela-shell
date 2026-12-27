import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland
import Quickshell.Widgets
import "I18n.js" as T

// The windows of a program as small live pictures, above its icon in the dock. KWin is asked for pictures only while this is open.
PanelWindow {
    id: win
    property var apps: []           // the programs in the dock, see Dock.qml
    property real left: 0           // where the dock begins on the screen
    property var at: null           // the icon the pointer rests on, and its program
    property string app: ""
    property var next: null         // [icon, program]: where the pointer is now
    property var hushed: null       // this icon was clicked: quiet until the pointer has left it
    readonly property var windows: apps.find(a => a.id === app)?.windows ?? []
    readonly property var entry: DesktopEntries.applications.values.find(a => a.id === app) ?? null
    readonly property var player: Mpris.players.values.find(p => p.trackTitle !== "" && plays(p)) ?? null
    // a player names its program, or carries the process number in its bus name
    function plays(p) { const n = p.dbusName.match(/instance_?(\d+)/)?.[1]; return (p.desktopEntry || p.identity).toLowerCase() === app.toLowerCase() || !!n && windows.some(w => w.pid === Number(n)) }

    // the pointer comes to an icon or leaves it
    function over(icon, id, inside) {
        if (inside) { next = [icon, id]; gone.stop(); if (icon !== hushed) { wait.interval = open ? 70 : 450; wait.restart() } }
        else if (next?.[0] === icon) { next = null; hushed = null; wait.stop(); if (!hand.hovered) gone.restart() }
    }
    function hush(icon) { hushed = icon; wait.stop(); open = false }
    Timer { id: wait; onTriggered: { if (!win.next || !Prefs.previews || Ui.popup !== "") return; if (apps.find(a => a.id === win.next[1])?.windows.length) { win.at = win.next[0]; win.app = win.next[1]; win.open = true } else win.open = false } }
    Timer { id: gone; interval: 280; onTriggered: win.open = false }
    onWindowsChanged: if (!windows.length) open = false
    Connections { target: Ui; function onPopupChanged() { if (Ui.popup !== "") win.open = false } function onLockedChanged() { win.open = false } }

    // it grows upwards out of the dock and goes back the same way
    property bool open: false
    property real up: open ? 1 : 0
    Behavior on up { NumberAnimation { duration: Theme.ms(win.open ? 240 : 150); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    visible: open || up > 0
    WlrLayershell.namespace: "utility"      // it moves by itself
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Theme.radius }
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true; left: true; right: true }
    margins.bottom: 32      // and 34 for the shadow
    implicitHeight: Math.max(1, face.full + 68); color: "transparent"
    mask: Region { item: face }

    // side by side; many windows become smaller and take more rows
    readonly property int room: screen.width - 40
    readonly property int card: windows.length * 224 > room * 2 ? 148 : 216
    readonly property int columns: Math.max(1, Math.min(windows.length, Math.floor(room / (card + 8))))

    Surface {
        id: face
        readonly property real full: col.height + 20
        width: grid.width + 20; height: Math.round(full * win.up); anchors { bottom: parent.bottom; bottomMargin: 34 } opacity: Math.min(1, win.up * 1.6)
        x: Math.max(8, Math.min(win.screen.width - width - 8, win.left + (win.at?.parent ? win.at.parent.x + win.at.x + win.at.width / 2 : 0) - width / 2))
        HoverHandler { id: hand; onHoveredChanged: if (hovered) gone.stop(); else if (!win.next) gone.restart() }
        behind: Behind.at(win.screen, x, win.screen.height - 66 - full, width, full)
        Item {
            anchors.fill: parent; clip: win.up < 1
            Column {
                id: col; x: 10; y: 10; spacing: 8
                Grid {
                    id: grid; columns: win.columns; spacing: 8
                    Repeater {
                        model: ScriptModel { values: win.visible ? win.windows : []; objectProp: "id" }
                        Rectangle {
                            id: it; required property var modelData
                            width: win.card; height: pic.height + 40; radius: 10
                            color: modelData.active ? Qt.alpha(Theme.accent, area.containsMouse ? .3 : .22) : Qt.alpha(Theme.ink, area.containsMouse ? .13 : .06)
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Accessible.role: Accessible.Button; Accessible.name: modelData.title; Accessible.onPressAction: go()
                            function go() { Windows.show(modelData); win.open = false }
                            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; onClicked: e => { if (e.button === Qt.MiddleButton) Windows.close(it.modelData); else it.go() } }
                            Text { x: 10; width: parent.width - 46; height: 32; verticalAlignment: Text.AlignVCenter; text: it.modelData.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 12 }
                            Rectangle {
                                anchors { right: parent.right; rightMargin: 6 } y: 5; width: 22; height: 22; radius: 11; color: Qt.alpha(Theme.ink, shut.containsMouse ? .22 : 0)
                                Accessible.role: Accessible.Button; Accessible.name: T.tr("Close") + ": " + it.modelData.title; Accessible.onPressAction: Windows.close(it.modelData)
                                Icon { anchors.centerIn: parent; implicitSize: 12; name: "window-close-symbolic"; opacity: shut.containsMouse ? 1 : .7 }
                                MouseArea { id: shut; anchors.fill: parent; hoverEnabled: true; onClicked: Windows.close(it.modelData) }
                            }
                            ClippingRectangle {
                                id: pic; x: 8; y: 32; width: parent.width - 16; height: Math.round(width * 9 / 16); radius: 6; color: Qt.alpha(Theme.ink, .05)
                                Icon { anchors.centerIn: parent; implicitSize: 40; name: win.entry?.icon || Windows.icon(win.app); visible: !(live.item?.ready ?? false) }
                                // a window that does not want to be in pictures keeps its icon
                                Loader { id: live; anchors.fill: parent; active: !it.modelData.secret; Component.onCompleted: setSource("DockPicture.qml", { window: it.modelData.id }) }
                            }
                        }
                    }
                }
                Item {
                    visible: !!win.player; width: grid.width; height: 34
                    Column { anchors { left: parent.left; leftMargin: 10; right: ctl.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        Text { width: parent.width; text: win.player?.trackTitle ?? ""; color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { visible: text !== ""; width: parent.width; text: win.player?.trackArtist ?? ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                    Row { id: ctl; anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 4
                        Round { width: 28; height: 28; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); opacity: win.player?.canGoPrevious ? 1 : .4; onHit: if (win.player?.canGoPrevious) win.player.previous() }
                        Round { width: 28; height: 28; icon: win.player?.isPlaying ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); onHit: if (win.player?.canTogglePlaying) win.player.togglePlaying() }
                        Round { width: 28; height: 28; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); opacity: win.player?.canGoNext ? 1 : .4; onHit: if (win.player?.canGoNext) win.player.next() } }
                }
            }
        }
    }
}
