import QtQuick
import "I18n.js" as T

// An open folder. Its programs can be put in another order, or carried out over the edge.
Item {
    id: view
    property string key: ""            // empty: closed
    property Item backdrop
    property real ic: 80
    property point origin              // the middle of the folder on the screen, it grows from there
    property int chosen: -1
    property bool leaving: false       // a program is being carried out
    readonly property bool open: key !== "" && !leaving
    readonly property bool naming: title.activeFocus
    property string last: ""           // still shown while it closes
    readonly property var apps: PadStore.folders[last]?.apps ?? []
    property var live: null            // the order while one is in the hand
    property string held: ""
    property point hand
    property point grip
    property bool moving: false
    signal menu(string id, point p)
    signal run(string id)
    signal out(string id, point p)
    signal carriedOut(point p)
    signal droppedOut()
    signal lost()
    signal done()                      // give the keyboard back

    readonly property int columns: Math.min(5, Math.max(3, Math.ceil(Math.sqrt(apps.length * 1.6))))
    readonly property int cw: Math.min(164, Math.floor((width - 120) / columns))
    readonly property int ch: ic + 62
    readonly property int rows: Math.ceil(apps.length / columns)
    onKeyChanged: { if (key) last = key; chosen = -1; live = null; held = ""; leaving = false; flick.contentY = 0 }
    onAppsChanged: if (key && !leaving && !apps.length) key = ""
    function name() { title.forceActiveFocus(); title.selectAll() }
    function show(i) { const y = Math.floor(i / columns) * ch; flick.contentY = Math.max(0, Math.min(Math.max(flick.contentY, y + ch - flick.height), y)) }
    function move(d) { if (!apps.length) return; chosen = chosen < 0 ? 0 : Math.abs(d) === 1 ? Math.max(0, Math.min(apps.length - 1, chosen + d)) : chosen + d >= 0 && chosen + d < apps.length ? chosen + d : chosen; show(chosen) }
    function soft() { moving = true; still.restart() }
    Timer { id: still; interval: 500; onTriggered: view.moving = false }

    property real shown: open ? 1 : 0
    Behavior on shown { NumberAnimation { duration: view.open ? 240 : 160; easing.type: Easing.OutCubic } }
    visible: shown > 0 || leaving
    MouseArea { anchors.fill: parent; enabled: view.open; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: { view.done(); view.key = "" } onWheel: {} }

    TextInput {
        id: title; anchors { horizontalCenter: box.horizontalCenter; bottom: box.top; bottomMargin: 18 } width: Math.min(box.width, 460); horizontalAlignment: TextInput.AlignHCenter
        opacity: view.shown; enabled: view.open; text: PadStore.folders[view.last]?.name ?? ""; color: Theme.ink; font.pixelSize: 26; font.weight: Font.DemiBold; maximumLength: 60; clip: true; selectByMouse: true; selectionColor: Theme.accent; selectedTextColor: Theme.dark
        Accessible.role: Accessible.EditableText; Accessible.name: T.tr("Name of the folder")
        onEditingFinished: { PadStore.rename(view.last, text); text = Qt.binding(() => PadStore.folders[view.last]?.name ?? "") }
        Keys.onReturnPressed: view.done(); Keys.onEnterPressed: view.done(); Keys.onEscapePressed: { text = PadStore.folders[view.last]?.name ?? ""; view.done() }
        Rectangle { z: -1; anchors { fill: parent; margins: -8 } radius: 14; color: Qt.alpha(Theme.ink, title.activeFocus ? .12 : over.hovered ? .07 : 0); border { width: title.activeFocus ? 1 : 0; color: Qt.alpha(Theme.accent, .5) } Behavior on color { ColorAnimation { duration: 120 } } }
        HoverHandler { id: over; cursorShape: Qt.IBeamCursor }
    }
    Glass {
        id: box; anchors.centerIn: parent; backdrop: view.backdrop; radius: 30; tint: Qt.alpha(Theme.base, .5)
        width: view.columns * view.cw + 40; height: Math.min(3, Math.max(1, view.rows)) * view.ch + 40; opacity: view.shown
        transform: Scale { origin { x: view.origin.x - box.x; y: view.origin.y - box.y } xScale: .3 + .7 * view.shown; yScale: xScale }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton }
        Flickable {
            id: flick; anchors { fill: parent; margins: 20 } contentHeight: view.rows * view.ch; clip: view.rows > 3; boundsBehavior: Flickable.StopAtBounds; interactive: view.rows > 3
            Repeater {
                model: view.apps
                PadTile {
                    id: tile
                    required property string modelData
                    required property int index
                    readonly property int slot: view.live ? view.live.indexOf(modelData) : index
                    readonly property point pos: held ? Qt.point(view.hand.x - box.x - 20 - view.grip.x, view.hand.y - box.y - 20 + flick.contentY - view.grip.y) : Qt.point(slot % view.columns * view.cw, Math.floor(slot / view.columns) * view.ch)
                    key: modelData; ic: view.ic; width: view.cw; height: view.ch; x: pos.x; y: pos.y; z: held ? 2 : 0; held: view.held === modelData; lit: view.chosen === index
                    Behavior on x { enabled: view.moving && !tile.held; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: view.moving && !tile.held; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    onHit: view.run(modelData); onMenu: p => view.menu(modelData, p)
                    onLifted: (p, grip) => { view.chosen = -1; view.live = view.apps.slice(); view.grip = grip; view.hand = p; view.held = modelData }
                    onCarried: p => {
                        view.hand = p
                        if (view.leaving) { view.carriedOut(p); return }
                        if (p.x < box.x - 24 || p.x > box.x + box.width + 24 || p.y < box.y - 24 || p.y > box.y + box.height + 24) { view.leaving = true; view.out(modelData, p); return }
                        const c = Math.floor((p.x - box.x - 20) / view.cw), r = Math.floor((p.y - box.y - 20 + flick.contentY) / view.ch)
                        if (c < 0 || c >= view.columns || r < 0) return
                        const l = view.live.filter(k => k !== modelData), to = Math.min(l.length, r * view.columns + c)
                        if (to !== slot) { l.splice(to, 0, modelData); view.soft(); view.live = l }
                    }
                    onDropped: { if (view.leaving) { view.held = ""; view.droppedOut(); return } view.soft(); const l = view.live; view.held = ""; PadStore.arrangeIn(view.last, l); view.live = null }
                    onLost: { view.held = ""; view.live = null; if (view.leaving) view.lost() }
                }
            }
        }
    }
}
