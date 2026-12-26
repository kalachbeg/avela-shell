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
        width: Math.min(1180, parent.width - 24); height: Math.min(640, parent.height - 126); anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 66 + (1 - pop.shown) * 28; opacity: win.carried ? 0 : pop.fade; Behavior on opacity { enabled: pop.on; Glide { duration: Theme.quick } }
        MouseArea { anchors.fill: parent }
        Loader { id: body; anchors.fill: parent; active: pop.there; sourceComponent: sheet; onLoaded: item.start() }
    }
    Component { id: sheet; FocusScope {
        id: page
        property string kind: "clock"
        property string size: Widgets.kind(kind).first
        readonly property var it: Widgets.kind(kind)
        // what was typed is looked for in the names of the kinds and of their designs
        readonly property string asked: find.text.trim().toLocaleLowerCase()
        readonly property var kinds: Widgets.kinds.filter(k => !asked || [k.name, ...k.looks.map(l => l[1])].some(n => n.toLocaleLowerCase().includes(asked)))
        onKindsChanged: if (kinds.length && !kinds.some(k => k.id === kind)) kind = kinds[0].id
        onKindChanged: { size = it.first; view.contentY = 0 }
        function start() { find.text = ""; list.positionViewAtIndex(Math.max(0, kinds.findIndex(k => k.id === kind)), ListView.Contain); Qt.callLater(() => row(kind)?.forceActiveFocus()) }
        function row(id) { return list.itemAtIndex(kinds.findIndex(k => k.id === id)) }
        Keys.onEscapePressed: { if (win.carried) win.carried = null; else if (find.text) find.text = ""; else Ui.close() }

        // ---- the kinds
        Text { x: 24; y: 21; text: T.tr("Widgets"); color: Theme.ink; font.pixelSize: 18; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
        SetField { id: find; x: 14; y: 60; width: 208; icon: "search-symbolic"; hint: T.tr("Search"); Keys.onDownPressed: page.row(page.kind)?.forceActiveFocus(); onAccepted: page.row(page.kind)?.forceActiveFocus() }
        ListView {
            id: list; x: 14; y: 108; width: 208; height: parent.height - y - 14; model: page.kinds; spacing: 2; clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 2000
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property bool on: page.kind === modelData.id
                width: list.width; height: 40; radius: 11; color: on ? Qt.alpha(Theme.fill, .32) : over.containsMouse ? Qt.alpha(Theme.ink, .08) : "transparent"; border { width: activeFocus ? 2 : 0; color: Theme.ink }
                Behavior on color { Tint {} }
                activeFocusOnTab: on; Accessible.role: Accessible.PageTab; Accessible.name: modelData.name; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: page.kind = modelData.id
                function step(d) { const n = (index + d + list.count) % list.count; list.positionViewAtIndex(n, ListView.Contain); list.itemAtIndex(n)?.forceActiveFocus(); page.kind = page.kinds[n].id }
                Keys.onUpPressed: step(-1); Keys.onDownPressed: step(1); Keys.onRightPressed: tiles.itemAt(0)?.forceActiveFocus()
                Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: row.modelData.icon }
                Text { x: 45; width: parent.width - 53; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.name; color: Theme.ink; font.pixelSize: 13; font.weight: row.on ? Font.DemiBold : Font.Normal; elide: Text.ElideRight }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { row.forceActiveFocus(); page.kind = row.modelData.id } }
            }
        }
        SetScroll { view: list }
        Text { visible: !page.kinds.length; x: 28; y: 118; text: T.tr("Nothing found"); color: Theme.dim; font.pixelSize: 13 }

        // ---- the designs of the chosen one
        Text { id: what; x: 248; y: 21; text: page.it.name; color: Theme.ink; font.pixelSize: 18; font.weight: Font.DemiBold }
        Text { anchors { left: what.right; leftMargin: 14; baseline: what.baseline; right: sizes.left; rightMargin: 12 } text: T.tr("Drag one to its place, or click it."); color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
        SetChoice {
            id: sizes; anchors { right: shut.left; rightMargin: 14 } y: 16; width: whole
            model: ["s", "m", "l"].filter(s => page.it.sizes[s]).map(s => [s, Widgets.names[s]]); value: page.size; onPick: v => page.size = v
        }
        CalRound { id: shut; anchors { right: parent.right; rightMargin: 16 } y: 17; icon: "window-close-symbolic"; tip: T.tr("Close"); onHit: Ui.close() }

        Flickable {
            id: view; x: 240; y: 62; width: parent.width - x - 12; height: parent.height - y - 12; contentWidth: width; contentHeight: Math.max(height, rows * tall); clip: true; boundsBehavior: Flickable.StopAtBounds
            readonly property int count: page.it.looks.length
            readonly property int columns: count === 1 ? 1 : count < 5 ? 2 : 3
            readonly property int rows: Math.ceil(count / columns)
            // two rows are seen whole; of a third one a piece, so that it is clear that there is more
            readonly property real tall: rows === 1 ? Math.min(height, 380) : rows === 2 ? height / 2 : height / 2.18
            function show(t) { if (t.y < contentY) contentY = t.y; else if (t.y + t.height > contentY + height) contentY = t.y + t.height - height }
            Behavior on contentY { enabled: !view.moving; Glide { duration: Theme.quick } }
            Repeater {
                id: tiles; model: page.it.looks
                Item {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property var e: Widgets.tidy({ id: "sample", kind: page.kind, look: modelData[0], size: page.size })
                    readonly property size box: Widgets.box(e)
                    readonly property string text: modelData[1]
                    // only what can be seen is drawn
                    readonly property bool near: y + height > view.contentY - 40 && y < view.contentY + view.height + 40
                    width: view.width / view.columns; height: view.tall; x: index % view.columns * width; y: Math.floor(index / view.columns) * height
                    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: T.tr("Add widget") + ": " + page.it.name + ", " + text; Accessible.focusable: true; Accessible.onPressAction: win.put(e)
                    onActiveFocusChanged: if (activeFocus) view.show(tile)
                    Keys.onReturnPressed: win.put(e); Keys.onEnterPressed: win.put(e); Keys.onSpacePressed: win.put(e)
                    Keys.onLeftPressed: (index % view.columns ? tiles.itemAt(index - 1) : page.row(page.kind))?.forceActiveFocus(); Keys.onRightPressed: tiles.itemAt(index + 1)?.forceActiveFocus()
                    Keys.onUpPressed: tiles.itemAt(index - view.columns)?.forceActiveFocus(); Keys.onDownPressed: tiles.itemAt(index + view.columns)?.forceActiveFocus()
                    ClippingRectangle {
                        id: shot; anchors { fill: parent; margins: 7; bottomMargin: 34 } radius: 16; color: Theme.base; border { width: tile.activeFocus ? 2 : 1; color: tile.activeFocus ? Theme.ink : grip.containsMouse ? Theme.accent : Theme.line }
                        Image { x: -width * .12; y: -height * .1; width: Math.max(parent.width, parent.height * 1.78) * 1.7; height: width / 1.78; source: Picture.source; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(960, 540) }
                        Loader {
                            active: tile.near; anchors.centerIn: parent; width: tile.box.width; height: tile.box.height; scale: Math.min(.9, (shot.width - 32) / width, (shot.height - 28) / height) * (grip.pressed ? .97 : grip.containsMouse ? 1.02 : 1); Behavior on scale { Glide { duration: Theme.quick } }
                            sourceComponent: WidgetSample { it: tile.e }
                        }
                    }
                    Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 } text: tile.text; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea {
                        id: grip; anchors.fill: shot; hoverEnabled: true; preventStealing: true; cursorShape: pressed && win.carried ? Qt.ClosedHandCursor : Qt.OpenHandCursor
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
        SetScroll { view: view }
    } }

    // ---- in the hand
    WidgetPlace { on: win.carried !== null; place: win.landing }
    Loader {
        active: win.carried !== null; x: win.hand.x - width / 2; y: win.hand.y - height / 2; width: win.big.width; height: win.big.height; opacity: .92
        sourceComponent: WidgetSample { it: win.carried ?? ({}) }
    }
}
