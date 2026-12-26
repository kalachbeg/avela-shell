import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "I18n.js" as T

// Every widget there is, on a piece of the wallpaper as it will look: drag one to its place, or click it.
PanelWindow {
    id: win
    Pop {
        id: pop; win: win; name: "widgets"
        onOpened: { win.carried = null; body.item?.start() }
        onOnChanged: if (!on) win.carried = null
    }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer && pop.still && !win.carried ? face : null; radius: Theme.radius }

    Binding { target: Ground; property: "wanted"; value: true; when: pop.there; restoreMode: Binding.RestoreNone }
    property var carried: null       // the entry in the hand
    property point hand
    readonly property var others: carried ? Object.values(Widgets.layout(Widgets.those(screen), width, height)) : []
    readonly property size big: carried ? Widgets.box(carried) : Qt.size(0, 0)
    readonly property rect landing: carried ? Widgets.snap(Qt.rect(hand.x - big.width / 2, hand.y - big.height / 2, big.width, big.height), others, width, height) : Qt.rect(0, 0, 0, 0)
    function put(e, place) { Widgets.arrived = Widgets.add(e.kind, e.look, e.size, screen, place); Ui.close() }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onPressed: Ui.close() }
    Surface {
        id: face
        width: Math.min(1100, parent.width - 24); height: Math.min(484, parent.height - 126); anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 66 + (1 - pop.shown) * 28; opacity: win.carried ? 0 : pop.fade; Behavior on opacity { enabled: pop.on; Glide { duration: Theme.quick } }
        MouseArea { anchors.fill: parent }
        Loader { id: body; anchors.fill: parent; active: pop.there; sourceComponent: sheet; onLoaded: item.start() }
    }
    Component { id: sheet; FocusScope {
        id: page
        property string kind: "clock"
        property string size: Widgets.kind(kind).first
        readonly property var it: Widgets.kind(kind)
        onKindChanged: { size = it.first; view.contentX = 0 }
        function start() { list.itemAt(Widgets.kinds.findIndex(k => k.id === kind))?.forceActiveFocus() }
        Keys.onEscapePressed: { if (win.carried) win.carried = null; else Ui.close() }

        Text { x: 24; y: 20; text: T.tr("Widgets"); color: Theme.ink; font.pixelSize: 17; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
        Column {
            x: 12; y: 60; width: 196; spacing: 2
            Repeater {
                id: list; model: Widgets.kinds
                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool on: page.kind === modelData.id
                    width: parent.width; height: Math.min(42, (page.height - 76) / Widgets.kinds.length - 2); radius: 11; color: on ? Qt.alpha(Theme.fill, .32) : over.containsMouse ? Qt.alpha(Theme.ink, .08) : "transparent"; border { width: activeFocus ? 2 : 0; color: Theme.ink }
                    Behavior on color { Tint {} }
                    activeFocusOnTab: on; Accessible.role: Accessible.PageTab; Accessible.name: modelData.name; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: page.kind = modelData.id
                    function step(d) { const n = (index + d + list.count) % list.count; list.itemAt(n).forceActiveFocus(); page.kind = Widgets.kinds[n].id }
                    Keys.onUpPressed: step(-1); Keys.onDownPressed: step(1); Keys.onRightPressed: tiles.itemAt(0)?.forceActiveFocus()
                    Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: row.modelData.icon }
                    Text { x: 46; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.name; color: Theme.ink; font.pixelSize: 13; font.weight: row.on ? Font.DemiBold : Font.Normal; elide: Text.ElideRight }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { row.forceActiveFocus(); page.kind = row.modelData.id } }
                }
            }
        }
        Text { x: 228; y: 23; width: sizes.x - x - 12; text: T.tr("Drag one to its place, or click it."); color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
        SetChoice {
            id: sizes; anchors { right: shut.left; rightMargin: 14 } y: 15; width: whole
            model: ["s", "m", "l"].filter(s => page.it.sizes[s]).map(s => [s, Widgets.names[s]]); value: page.size; onPick: v => page.size = v
        }
        CalRound { id: shut; anchors { right: parent.right; rightMargin: 16 } y: 16; icon: "window-close-symbolic"; tip: T.tr("Close"); onHit: Ui.close() }

        // three in a row, a second row when there are more
        Flickable {
            id: view; x: 220; y: 60; width: parent.width - x - 14; height: parent.height - y - 14; contentWidth: width; contentHeight: height; clip: true; interactive: false
            readonly property int count: page.it.looks.length
            readonly property int columns: Math.max(2, Math.min(3, count))
            readonly property int rows: Math.ceil(count / columns)
            Repeater {
                id: tiles; model: page.it.looks
                Item {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property var e: Widgets.tidy({ id: "sample", kind: page.kind, look: modelData[0], size: page.size })
                    readonly property size box: Widgets.box(e)
                    readonly property string text: modelData[1]
                    // the second row stands in the middle when it is not full
                    readonly property int here: Math.floor(index / view.columns)
                    readonly property int mates: Math.min(view.columns, view.count - here * view.columns)
                    width: view.width / view.columns; height: view.height / view.rows; x: (index % view.columns + (view.columns - mates) / 2) * width; y: here * height
                    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: T.tr("Add widget") + ": " + page.it.name + ", " + text; Accessible.focusable: true; Accessible.onPressAction: win.put(e)
                    Keys.onReturnPressed: win.put(e); Keys.onEnterPressed: win.put(e); Keys.onSpacePressed: win.put(e)
                    Keys.onLeftPressed: (tiles.itemAt(index - 1) ?? list.itemAt(Widgets.kinds.indexOf(page.it))).forceActiveFocus(); Keys.onRightPressed: tiles.itemAt(index + 1)?.forceActiveFocus()
                    ClippingRectangle {
                        id: shot; anchors { fill: parent; margins: 6; bottomMargin: 32 } radius: 14; color: Theme.base; border { width: tile.activeFocus ? 2 : 1; color: tile.activeFocus ? Theme.ink : over.containsMouse ? Theme.accent : Theme.line }
                        Image { x: -width * .12; y: -height * .1; width: Math.max(parent.width, parent.height * 1.78) * 1.7; height: width / 1.78; source: Picture.source; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(960, 540) }
                        WidgetSample { anchors.centerIn: parent; it: tile.e; width: tile.box.width; height: tile.box.height; scale: Math.min(.82, (shot.width - 28) / width, (shot.height - 24) / height) * (over.pressed ? .97 : 1); Behavior on scale { Glide { duration: Theme.quick } } }
                    }
                    Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 7 } text: tile.text; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea {
                        id: over; anchors.fill: shot; hoverEnabled: true; preventStealing: true; cursorShape: pressed && win.carried ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property point from
                        property bool moved: false
                        function at(e) { return mapToItem(null, e.x, e.y) }
                        onPressed: e => { from = at(e); moved = false }
                        onPositionChanged: e => { if (!pressed) return; const p = at(e); if (!moved && Math.hypot(p.x - from.x, p.y - from.y) > 8) { moved = true; win.hand = p; win.carried = tile.e } if (win.carried) win.hand = p }
                        onReleased: e => { if (moved && win.carried) { const c = win.carried, p = Widgets.written(win.landing, win.width, win.height); win.carried = null; win.put(c, p) } else if (!moved && containsMouse) win.put(tile.e) }
                        onCanceled: win.carried = null
                    }
                }
            }
        }
    } }

    // ---- in the hand
    WidgetPlace { on: win.carried !== null; place: win.landing }
    Loader {
        active: win.carried !== null; x: win.hand.x - width / 2; y: win.hand.y - height / 2; width: win.big.width; height: win.big.height; opacity: .92
        sourceComponent: WidgetSample { it: win.carried ?? ({}) }
    }
}
