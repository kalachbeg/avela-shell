import QtQuick
import QtQuick.Effects
import Quickshell
import "I18n.js" as T

// One widget on the desktop: its plate or its shadow, the pointer, the keys and the menu. A short tremble of the hand never moves it: it has to be drawn a good way, or held for a moment first.
Item {
    id: frame
    required property var it
    required property Item board          // WidgetLayer.qml
    property rect place                   // where it stands
    readonly property var kind: Widgets.kind(it.kind)
    readonly property bool round: it.look === "hands"      // the dial is its plate
    readonly property bool plate: round || (it.plate ?? (it.look !== "open" && it.kind !== "photo" && !kind.bare))
    readonly property bool held: hand.held
    property alias body: load.item
    property bool settled: false          // the first place is simply there
    readonly property point at: held ? hand.at : Qt.point(place.x, place.y)
    x: at.x; y: at.y; width: place.width; height: place.height; z: held ? 2 : activeFocus ? 1 : 0
    scale: held ? 1.03 : 1; Behavior on scale { Glide {} }
    Behavior on x { enabled: frame.settled && !frame.held; Glide {} }
    Behavior on y { enabled: frame.settled && !frame.held; Glide {} }
    Component.onCompleted: { Qt.callLater(() => frame.settled = true); if (Widgets.arrived === it.id) { Widgets.arrived = ""; hello.start() } }

    activeFocusOnTab: true; onActiveFocusChanged: if (!activeFocus) board.keyed = true
    Accessible.role: Accessible.Grouping; Accessible.name: kind.name + (body?.words ? ", " + body.words : ""); Accessible.focusable: true; Accessible.onPressAction: body?.hit()

    // ---- what is behind it
    readonly property var ground: Ground.under(place, board.width, board.height)
    readonly property var free: Ground.ink(ground)
    Component.onDestruction: board.drop(it.id)
    // the plate is as solid as the wallpaper needs for the quieter text on it: its bright places for light text, its dark ones for dark
    readonly property real solid: { const m = Theme.material, g = ground; if (!g) return .7; const e = (m.night ? g.high : g.low) ** .45, v = Qt.rgba(e, e, e, 1); let a = .66; while (a < .94 && (Ground.apart(m.light(m.mix(m.mix(v, Theme.base, a), Theme.ink, .68)), m.light(m.mix(v, Theme.base, a)))) < 5.4) a += .02; return a }
    Glass {
        visible: frame.plate; anchors.centerIn: parent; width: frame.round ? Math.min(parent.width, parent.height) : parent.width; height: frame.round ? width : parent.height
        backdrop: frame.board.picture; follow: Qt.point(frame.x, frame.y); radius: frame.round ? width / 2 : Theme.radius + 6; tint: Qt.alpha(Theme.base, frame.solid)
    }

    Loader {
        id: load; anchors.fill: parent; asynchronous: true
        source: "Widget" + frame.it.kind[0].toUpperCase() + frame.it.kind.slice(1) + ".qml"
        onLoaded: {
            item.it = Qt.binding(() => frame.it); item.screen = Qt.binding(() => frame.board.screen); item.seen = Qt.binding(() => frame.board.seen); item.plate = Qt.binding(() => frame.plate)
            item.ink = Qt.binding(() => frame.plate ? Theme.ink : frame.free.ink); item.dim = Qt.binding(() => frame.plate ? Theme.dim : Qt.alpha(frame.free.ink, .86)); item.back = Qt.binding(() => frame.plate ? Theme.base : frame.free.back)
            item.tint = Qt.binding(() => frame.plate ? Theme.accent : Ground.tint(frame.free))
        }
        opacity: status === Loader.Ready ? 1 : 0; Behavior on opacity { Glide {} }
        layer.enabled: !frame.plate && frame.it.kind !== "photo"
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: frame.free.back; shadowOpacity: .35 + .5 * frame.free.need; shadowBlur: .7; blurMax: 28; shadowVerticalOffset: 1; autoPaddingEnabled: true }
    }

    // ---- the pointer. The hand lies below what is in the widget, so buttons and text come first
    MouseArea {
        id: hand; parent: load; z: -1; anchors.fill: parent; preventStealing: true
        property point from
        property point at
        property bool held: false
        property bool waited: false
        Timer { id: wait; interval: 260; onTriggered: hand.waited = true }
        function lift(p) { at = Qt.point(frame.place.x, frame.place.y); held = true; frame.board.held = frame }
        onPressed: e => { const p = mapToItem(frame.board, e.x, e.y); from = p; waited = false; wait.restart(); frame.forceActiveFocus(Qt.MouseFocusReason); frame.board.keyed = false }
        onPositionChanged: e => {
            const p = mapToItem(frame.board, e.x, e.y), far = Math.hypot(p.x - from.x, p.y - from.y)
            if (!held && far > (waited ? 6 : 24)) lift(p)
            if (held) { at = Qt.point(frame.place.x + p.x - from.x, frame.place.y + p.y - from.y); frame.board.aim(frame, p) }
        }
        onReleased: e => { wait.stop(); if (held) { frame.board.land(frame, mapToItem(frame.board, e.x, e.y)); held = false } }
        onCanceled: { wait.stop(); held = false; frame.board.held = null }
        onClicked: e => { if (!frame.held && Math.hypot(mapToItem(frame.board, e.x, e.y).x - from.x, mapToItem(frame.board, e.x, e.y).y - from.y) < 8) frame.body?.hit() }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => { frame.forceActiveFocus(Qt.MouseFocusReason); frame.board.keyed = false; frame.menu(mapToItem(frame.board, e.x, e.y), false) } }
    Rectangle { anchors { fill: parent; margins: frame.plate ? 0 : -6 } visible: frame.activeFocus && frame.board.keyed; radius: frame.round ? height / 2 : Theme.radius + 6; color: "transparent"; border { width: 2; color: frame.plate ? Theme.ink : frame.free.ink } }

    // just put there: here it is
    Rectangle { id: halo; anchors { fill: parent; margins: -8 } opacity: 0; visible: opacity > 0; radius: Theme.radius + 14; color: "transparent"; border { width: 3; color: Theme.accent } }
    SequentialAnimation { id: hello; PauseAnimation { duration: Theme.ms(260) } NumberAnimation { target: halo; property: "opacity"; to: 1; duration: Theme.settle } PauseAnimation { duration: 500 } NumberAnimation { target: halo; property: "opacity"; to: 0; duration: Theme.slow } }

    Keys.onPressed: e => {
        if (body?.busy) { if (e.key === Qt.Key_Escape) { forceActiveFocus(); e.accepted = true } return }      // somebody is writing in it
        frame.board.keyed = true
        const step = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[e.key]
        if (held && e.key === Qt.Key_Escape) { hand.held = false; frame.board.held = null }
        else if (step && e.modifiers & Qt.ControlModifier) frame.board.push(frame, step[0], step[1])
        else if (step) frame.board.walk(frame, step[0], step[1])
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) body?.hit()
        else if (e.key === Qt.Key_Delete) Widgets.remove(it.id)
        else if (e.key === Qt.Key_Menu || e.key === Qt.Key_F10 && e.modifiers & Qt.ShiftModifier) menu(Qt.point(x + width / 2, y + Math.min(height / 2, 80)), true)
        else if (e.key === Qt.Key_Escape) frame.board.leave()
        else return
        e.accepted = true
    }
    function menu(p, byKey) {
        const tick = on => on ? "checkmark-symbolic" : "", l = Widgets.sizes(it).map(s => ({ text: Widgets.names[s], icon: tick(s === it.size), run: () => Widgets.change(it.id, { size: s }) }))
        l.push(null)
        if (kind.looks.length > 1) l.push(...kind.looks.map(k => ({ text: k[1], icon: tick(k[0] === it.look), run: () => Widgets.change(it.id, { look: k[0] }) })), null)
        const own = body?.more ?? []; if (own.length) l.push(...own.map(o => o && Object.assign({}, o, { icon: o.icon ?? tick(o.on) })), null)
        if (kind.bare && !round) l.push({ text: T.tr("On a card"), icon: tick(plate), run: () => Widgets.change(it.id, { plate: !plate }) }, null)
        l.push({ text: T.tr("Remove"), icon: "edit-delete-symbolic", run: () => Widgets.remove(it.id) })
        Desk.show("menu", { point: p, entries: l, byKey: byKey }, frame.board.screen)
    }
}
