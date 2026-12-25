import QtQuick
import "I18n.js" as T

// A program or a folder. It reports what the pointer does, whoever shows it decides.
// All points are in the coordinates of the window.
MouseArea {
    id: tile
    property string key
    property real ic: 88
    property bool lit: false         // chosen with the keys
    property bool target: false      // something is about to be dropped on it
    property bool held: false        // in the hand
    property bool fixed: false       // cannot be dragged
    readonly property var folder: PadStore.folders[key] ?? null
    readonly property var entry: PadStore.byId[key] ?? null
    readonly property string name: folder ? folder.name : entry?.name ?? ""
    readonly property bool faint: PadStore.hidden.includes(key)
    signal hit()
    signal menu(point p)
    signal lifted(point p, point grip)
    signal carried(point p)
    signal dropped()
    signal lost()
    signal swiping(real d)      // a finger on the screen turns the page, unless it rested first
    signal swiped(real d)

    hoverEnabled: true; preventStealing: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
    property point from
    property bool moved: false
    property bool carrying: false
    property bool finger: false
    property bool rested: false
    function here(e) { return mapToItem(null, e.x, e.y) }
    onPressed: e => { from = here(e); moved = carrying = rested = false; finger = e.source !== Qt.MouseEventNotSynthesized }
    onPressAndHold: if (finger && !moved) rested = true
    onPositionChanged: e => {
        if (!pressed || !(pressedButtons & Qt.LeftButton) || fixed) return
        const p = here(e)
        if (!moved && Math.hypot(p.x - from.x, p.y - from.y) < 9) return
        if (!moved) { moved = true; if (!finger || rested) { carrying = true; lifted(p, mapFromItem(null, from.x, from.y)) } }
        if (carrying) carried(p); else swiping(p.x - from.x)
    }
    onReleased: e => { if (carrying) dropped(); else if (moved) swiped(here(e).x - from.x); carrying = false }
    onCanceled: { if (carrying) lost(); carrying = false }
    onClicked: e => { if (moved) return; if (e.button === Qt.RightButton) menu(here(e)); else hit() }
    Accessible.role: Accessible.Button; Accessible.name: folder ? name + ", " + T.tr("Folder") : name; Accessible.focusable: true; Accessible.selected: lit
    Accessible.onPressAction: hit()

    Rectangle {
        anchors { fill: parent; margins: 5 } radius: 24; color: Qt.alpha(Theme.ink, tile.lit ? .13 : .07); border { width: tile.lit ? 1 : 0; color: Qt.alpha(Theme.accent, .7) }
        opacity: tile.lit || (tile.containsMouse && !tile.held && !tile.target) ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 120 } }
    }
    Rectangle {     // here a folder will be
        anchors.centerIn: art; width: tile.ic * 1.12; height: width; radius: width * .25; color: Qt.alpha(Theme.accent, .16); border { width: 2; color: Theme.accent }
        opacity: tile.target ? 1 : 0; scale: tile.target ? 1 : .85
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
    }
    Item {
        id: art; width: tile.ic; height: tile.ic; anchors.horizontalCenter: parent.horizontalCenter; y: Math.round((tile.height - tile.ic - 30) / 2)
        opacity: tile.faint ? .4 : 1
        scale: tile.held ? 1.14 : tile.target ? .8 : tile.pressed && !tile.moved ? .92 : 1; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Icon { visible: !tile.folder; anchors.fill: parent; name: tile.folder ? "" : tile.entry?.icon ?? "" }
        Rectangle {
            visible: tile.folder !== null; anchors { fill: parent; margins: tile.ic * .03 } radius: width * .25; border { width: 1; color: Qt.alpha(Theme.ink, .2) }
            gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.ink, .2) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .11) } }
            Grid {
                anchors.centerIn: parent; spacing: tile.ic * .06
                readonly property int n: (tile.folder?.apps.length ?? 0) > 4 ? 3 : 2
                columns: n; rows: n
                Repeater { model: tile.folder?.apps.slice(0, parent.n * parent.n) ?? []; Icon { required property string modelData; implicitSize: Math.round(tile.ic * (parent.n === 3 ? .21 : .33)); name: PadStore.byId[modelData]?.icon ?? "" } }
            }
        }
    }
    Text {
        anchors { top: art.bottom; topMargin: 10; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
        text: tile.name; textFormat: Text.PlainText; color: Theme.ink; opacity: tile.held ? 0 : tile.faint ? .5 : 1; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
    }
}
