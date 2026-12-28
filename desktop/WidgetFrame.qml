import QtQuick
import QtQuick.Effects
import Quickshell
import "I18n.js" as T

// One widget on the desktop: its plate or its shadow, the pointer, the keys and the menu. A short tremble of the hand never moves it. Held still for a moment, or by its small handle, all of them can be arranged.
Item {
    id: frame
    required property var it
    required property Item board          // WidgetLayer.qml
    property rect place                   // where it stands
    readonly property var kind: Widgets.kind(it.kind)
    WidgetSkin { id: skin; it: frame.it; under: Ground.under(frame.place, frame.board.width, frame.board.height) }
    readonly property bool round: skin.round
    readonly property bool plate: skin.plate
    readonly property bool editing: Widgets.editing
    readonly property bool chosen: editing && Widgets.chosen === it.id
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
    Component.onDestruction: board.drop(it.id)
    Glass {
        visible: skin.ground === "glass"; anchors.centerIn: parent; width: frame.round ? Math.min(parent.width, parent.height) : parent.width; height: frame.round ? width : parent.height
        backdrop: visible ? frame.board.picture : null; follow: Qt.point(frame.x, frame.y); radius: frame.round ? width / 2 : Theme.radius + 6; tint: skin.fill
    }
    Loader {
        active: skin.ground === "solid" || skin.ground === "tint"; anchors.centerIn: parent; width: frame.round ? Math.min(parent.width, parent.height) : parent.width; height: frame.round ? width : parent.height
        sourceComponent: Rectangle { radius: frame.round ? width / 2 : Theme.radius + 6; color: skin.fill; Behavior on color { Tint {} } Grain { anchors.fill: parent; radius: parent.radius } Rim { rim: skin.ground === "tint" ? 0 : material.rim; rind: skin.ground === "tint" ? 0 : material.rind; edge: skin.ground === "tint" ? "transparent" : material.edge; shade: material.night ? .3 : .18 } }
    }

    Loader {
        id: load; anchors.fill: parent; asynchronous: true
        source: "Widget" + frame.it.kind[0].toUpperCase() + frame.it.kind.slice(1) + ".qml"
        onLoaded: {
            item.it = Qt.binding(() => frame.it); item.screen = Qt.binding(() => frame.board.screen); item.seen = Qt.binding(() => frame.board.seen); skin.dress(item)
        }
        opacity: status === Loader.Ready ? 1 : 0; Behavior on opacity { Glide {} }
        layer.enabled: !frame.plate && !skin.own
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: skin.free.back; shadowOpacity: .35 + .5 * skin.free.need; shadowBlur: .7; blurMax: 28; shadowVerticalOffset: 1; autoPaddingEnabled: true }
    }

    // ---- the pointer. The hand lies below what is in the widget, so buttons and text come first; while they are arranged it lies above
    MouseArea {
        id: hand; parent: frame.editing ? frame : load; z: frame.editing ? 1 : -1; anchors.fill: parent; preventStealing: true; hoverEnabled: frame.editing; cursorShape: !frame.editing ? Qt.ArrowCursor : held ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property point from
        property point at
        property bool held: false
        property bool waited: false
        property bool lingered: false      // held still for so long that they are arranged now
        Timer { id: wait; interval: 220; onTriggered: hand.waited = true }
        Timer { id: rest; interval: 650; onTriggered: { hand.lingered = true; Widgets.edit(frame.it.id) } }
        function lift(p) { at = Qt.point(frame.place.x, frame.place.y); held = true; frame.board.held = frame }
        onPressed: e => { const p = mapToItem(frame.board, e.x, e.y); from = p; waited = false; lingered = false; wait.restart(); if (!frame.editing) rest.restart(); frame.forceActiveFocus(Qt.MouseFocusReason); frame.board.keyed = false }
        onPositionChanged: e => {
            if (!pressed) return
            const p = mapToItem(frame.board, e.x, e.y), far = Math.hypot(p.x - from.x, p.y - from.y)
            if (far > 5) rest.stop()
            if (!held && far > (frame.editing || waited ? 4 : 12)) lift(p)
            if (held) { at = Qt.point(frame.place.x + p.x - from.x, frame.place.y + p.y - from.y); frame.board.aim(frame, p) }
        }
        onReleased: e => { wait.stop(); rest.stop(); if (held) { frame.board.land(frame, mapToItem(frame.board, e.x, e.y)); held = false; if (frame.editing) Widgets.chosen = frame.it.id } }
        onCanceled: { wait.stop(); rest.stop(); held = false; frame.board.held = null }
        onClicked: e => { const p = mapToItem(frame.board, e.x, e.y); if (lingered || frame.held || Math.hypot(p.x - from.x, p.y - from.y) >= 8) return; if (frame.editing) Widgets.chosen = frame.chosen ? "" : frame.it.id; else frame.body?.hit() }
    }
    MouseArea { anchors.fill: parent; z: 1; acceptedButtons: Qt.RightButton; onClicked: e => { frame.forceActiveFocus(Qt.MouseFocusReason); frame.board.keyed = false; frame.menu(mapToItem(frame.board, e.x, e.y), false) } }
    HoverHandler { id: over; enabled: !frame.editing }

    // ---- the handle that is there when the pointer is, and those for arranging
    Loader {
        z: 3; anchors { top: parent.top; right: parent.right; margins: 3 } active: over.hovered && !frame.editing && !frame.held && !Ui.locked
        sourceComponent: WidgetHandle { size: 26; icon: "view-more-symbolic"; tip: T.tr("Edit this widget"); up: true; delay: 350; onHit: Widgets.edit(frame.it.id) }
    }
    // they reach over the edge, where the frame itself gets no clicks: so they stand beside it, with room all around
    Loader { parent: frame.board; z: 3; x: frame.x - 20; y: frame.y - 20; width: frame.width + 40; height: frame.height + 40; active: frame.editing; sourceComponent: Item {
        Rectangle {
            anchors { fill: parent; margins: 15 } visible: opacity > 0; opacity: frame.held ? 0 : frame.chosen ? 1 : .45; Behavior on opacity { Glide { duration: Theme.quick } }
            radius: frame.round && Math.abs(width - height) < 1 ? width / 2 : Theme.radius + 11; color: "transparent"; border { width: 2; color: frame.chosen ? Theme.accent : Ground.pale }
        }
        WidgetHandle { x: 7; y: 7; icon: "window-close-symbolic"; tip: T.tr("Remove"); up: !frame.held; onHit: Widgets.remove(frame.it.id) }
        // drawn at the corner: the opposite one stays where it is, and the size goes along
        WidgetHandle {
            id: corner; visible: shown > 0 && Widgets.sizes(frame.it).length > 1; full: true
            readonly property bool west: grip.held ? grip.side : frame.place.x + frame.place.width / 2 > frame.board.width / 2
            x: west ? 7 : parent.width - width - 7; y: parent.height - height - 7
            icon: west ? "avela-corner-left" : "avela-corner-right"; tip: grip.held ? "" : T.tr("Size"); up: !frame.held
            MouseArea {
                id: grip; anchors { fill: parent; margins: -4 } hoverEnabled: true; preventStealing: true; cursorShape: corner.west ? Qt.SizeBDiagCursor : Qt.SizeFDiagCursor
                property bool held: false
                property bool side: false
                property point from
                property rect was
                onPressed: e => { from = mapToItem(frame.board, e.x, e.y); was = frame.place; side = corner.west; held = true; Widgets.chosen = "" }
                onPositionChanged: e => {
                    if (!held) return
                    const p = mapToItem(frame.board, e.x, e.y), w = was.width + (side ? from.x - p.x : p.x - from.x), h = was.height + p.y - from.y
                    const far = s => { const b = Widgets.box(Object.assign({}, frame.it, { size: s })); return Math.hypot(b.width - w, b.height - h) }
                    const best = Widgets.sizes(frame.it).reduce((a, s) => far(s) < far(a) - 6 ? s : a, frame.it.size)
                    if (best !== frame.it.size) frame.board.resize(frame, best, side ? was.x + was.width : was.x, was.y, side)
                }
                onReleased: { held = false; Widgets.chosen = frame.it.id }
                onCanceled: held = false
            }
        }
    } }
    Rectangle { anchors { fill: parent; margins: frame.plate ? 0 : -6 } visible: frame.activeFocus && frame.board.keyed; radius: frame.round ? height / 2 : Theme.radius + 6; color: "transparent"; border { width: 2; color: frame.plate ? Theme.ink : skin.free.ink } }

    // just put there: here it is
    Rectangle { id: halo; anchors { fill: parent; margins: -8 } opacity: 0; visible: opacity > 0; radius: Theme.radius + 14; color: "transparent"; border { width: 3; color: Theme.accent } }
    SequentialAnimation { id: hello; PauseAnimation { duration: Theme.ms(260) } NumberAnimation { target: halo; property: "opacity"; to: 1; duration: Theme.settle } PauseAnimation { duration: 500 } NumberAnimation { target: halo; property: "opacity"; to: 0; duration: Theme.slow } }

    Keys.onPressed: e => {
        if (body?.busy) { if (e.key === Qt.Key_Escape) { forceActiveFocus(); e.accepted = true } return }      // somebody is writing in it
        frame.board.keyed = true
        const step = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[e.key]
        if (held && e.key === Qt.Key_Escape) { hand.held = false; frame.board.held = null }
        else if (Widgets.editing && e.key === Qt.Key_Escape) { if (Widgets.chosen) Widgets.chosen = ""; else Widgets.done() }
        else if (e.key === Qt.Key_Plus || e.key === Qt.Key_Minus) Widgets.grow(it.id, e.key === Qt.Key_Plus ? 1 : -1)
        else if (e.key === Qt.Key_Z && e.modifiers & Qt.ControlModifier && Widgets.editing) Widgets.undo()
        else if (Widgets.editing && [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(e.key)) { Widgets.chosen = it.id; Qt.callLater(frame.board.toPanel) }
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
        const tick = on => on ? "checkmark-symbolic" : "", l = [{ text: T.tr("Edit this widget"), icon: "document-edit-symbolic", run: () => Widgets.edit(it.id) }, null, ...Widgets.sizes(it).map(s => ({ text: Widgets.names[s], icon: tick(s === it.size), run: () => Widgets.change(it.id, { size: s }) })), null]
        const own = body?.more ?? []; if (own.length) l.push(...own.map(o => o && Object.assign({}, o, { icon: o.icon ?? tick(o.on) })), null)
        l.push({ text: T.tr("Duplicate"), icon: "edit-copy-symbolic", run: () => Widgets.copy(it.id) }, { text: T.tr("Remove"), icon: "edit-delete-symbolic", run: () => Widgets.remove(it.id) })
        Desk.show("menu", { point: p, entries: l, byKey: byKey }, frame.board.screen)
    }
}
