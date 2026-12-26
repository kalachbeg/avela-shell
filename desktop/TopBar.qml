import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "I18n.js" as T

PanelWindow {
    id: bar
    WlrLayershell.namespace: "dock"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Math.round(face.radius); bottomLeftRadius: Math.round(face.bottomLeftRadius); bottomRightRadius: Math.round(face.bottomRightRadius) }
    anchors { top: true; left: true; right: true }
    // hidden, or away while a window fills the screen: it waits above and comes when the pointer rests at the edge. A window that fills the screen makes room for it
    readonly property bool hides: Prefs.bar === "hidden" || Prefs.bar === "away" && Windows.filled(screen)
    readonly property bool away: hides && !held && (Ui.popup === "" || Ui.bare)
    property bool held: false      // the pointer is there, or was a moment ago
    // above a window that fills the screen it lies at the edge and runs from side to side, without corners, line or shadow and no thicker than before; the window gets the rest
    readonly property bool wide: Windows.filled(screen)
    readonly property int takes: wide ? 36 : 52
    property real fill: wide ? 1 : 0
    Behavior on fill { Glide {} }
    readonly property real side: 8 * (1 - fill)      // free on the left, on the right and above
    readonly property real low: 36 + side        // where it ends, for the panels that hang from it
    exclusiveZone: away ? 0 : takes
    implicitHeight: 52      // with room for the shadow; only the bar itself takes the pointer
    // the bar slides, what takes the pointer does not: at the very edge the pointer would lose the bar as soon as it comes down
    mask: Region { x: bar.hides ? 0 : face.x; y: bar.hides ? 0 : face.y; width: bar.hides ? bar.width : face.width; height: bar.away ? 2 : bar.hides ? bar.takes : face.height }
    color: "transparent"
    // one glass for the bar and the panel that hangs from it: both have to be readable
    readonly property color under: Behind.at(screen, 8, 8, width - 16, 36)
    property color tone: Theme.glass(hung ? Behind.harder(under, Ui.hung.behind) : under)
    Behavior on tone { Tint {} }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // where the buttons are, for the panels that hang from them
    function span(item) { const x = item.mapToItem(null, 0, 0).x; return [x, x + item.width] }
    function spot(name) { return name === "system" ? sign : name === "history" ? middle : states }
    Component.onCompleted: Ui.bars = Object.assign({}, Ui.bars, { [screen.name]: bar })
    Component.onDestruction: if (Ui.bars[screen?.name] === bar) delete Ui.bars[screen.name]
    readonly property var hung: Ui.hung && !Ui.hung.bare && Ui.hung.win.screen === screen ? Ui.hung.form : null
    Variants { model: Game.on || bar.screen !== Quickshell.screens[0] ? [] : Animals.hang; PetHang { required property string modelData; below: bar; kind: modelData } }
    HoverHandler { id: over; onHoveredChanged: { late.stop(); soon.stop(); if (!hovered) late.restart(); else if (bar.away) soon.restart(); else bar.held = true } }
    Timer { id: soon; interval: 140; onTriggered: bar.held = true }      // the pointer that only passes by on its way to a tab or a close button does not call it
    Timer { id: late; interval: 700; onTriggered: bar.held = false }
    Connections { target: Ui.drawn ? null : face.Window.window; function onFrameSwapped() { Ui.drawn = true } }
    Edge {
        id: face; x: bar.side; y: bar.away ? 2 - height : bar.side; width: bar.width - 2 * x; height: 36; radius: Theme.radius * (1 - bar.fill); color: bar.tone; rim { room: 8; shade: m.shade * (1 - bar.fill); rind: m.rind * (1 - bar.fill); rim: m.rim * (1 - bar.fill); edge: Qt.alpha(m.edge, m.edge.a * (1 - bar.fill)) } readonly property var m: Theme.material; place: Qt.point(x, y); opacity: bar.away ? 0 : 1; from: bar.hung ? bar.hung.gapFrom - x : 0; to: bar.hung ? bar.hung.gapTo - x : 0
        Loader {
            active: Animals.bar.length > 0 && !Game.on && bar.screen === Quickshell.screens[0]; anchors.fill: parent
            sourceComponent: PetYard { names: Animals.bar; k: 1; awake: !bar.away && !Ui.locked && Theme.pace > 0 && PowerProfiles.profile !== PowerProfile.PowerSaver; gaps: [[near.x + near.width + 14, middle.x - 10], [sky.x + sky.width + 14, far.x - 14]] }
        }
        Row {
            id: near
            anchors { left: parent.left; leftMargin: 15 - bar.side; top: parent.top; bottom: parent.bottom }
            MouseArea {
                id: sign; width: 30; height: parent.height
                Accessible.role: Accessible.Button; Accessible.name: T.tr("System"); Accessible.onPressAction: Ui.toggle("system", bar.screen)
                onClicked: Ui.toggle("system", bar.screen, sign)
                Icon { anchors.centerIn: parent; implicitSize: 20; name: "avela-start"; opacity: parent.pressed ? .7 : 1 }
            }
            Item { width: 10; height: 1 }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; Windows.step(-s) } } }
                Repeater {
                    model: Windows.desktops
                    MouseArea {
                        id: cell
                        required property var modelData
                        readonly property bool on: modelData.id === Windows.desktop?.id
                        width: dot.width + 8; height: 26; hoverEnabled: true
                        onClicked: Windows.goTo(modelData)
                        Rectangle {
                            id: dot; anchors.centerIn: parent; width: cell.on ? 26 : 8; height: 8; radius: 4
                            color: cell.on ? Qt.alpha(Theme.accent, Theme.glassy ? .42 : 1) : cell.containsMouse ? Theme.ink : Theme.glassy ? Qt.alpha(Theme.ink, .16) : Theme.soft
                            border { width: Theme.glassy ? 1 : 0; color: cell.on ? Theme.shine : Qt.alpha(Theme.ink, .5) }
                            Behavior on width { Glide {} }
                            Behavior on color { Tint {} }
                        }
                    }
                }
            }
            Item { width: 18; height: 1 }
            Text {
                anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 260); elide: Text.ElideRight; textFormat: Text.PlainText
                text: Windows.activeName || T.tr("Desktop"); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: middle; anchors.centerIn: parent; width: time.implicitWidth + 24; height: parent.height; hoverEnabled: true
            Accessible.role: Accessible.Button; Accessible.name: time.text; Accessible.onPressAction: Ui.toggle("history", bar.screen)
            onClicked: Ui.toggle("history", bar.screen, middle)
            Rectangle { anchors { fill: parent; topMargin: 7; bottomMargin: 7 } radius: height / 2; color: Theme.ink; opacity: Ui.popup === "history" ? .16 : parent.containsMouse ? .09 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
        }
        Text {
            id: time
            anchors.centerIn: parent; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold
            text: Qt.locale().toString(clock.date, "ddd d. MMM  · ") + Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat))
        }
        ForecastSign { id: sky; anchors { left: time.right; leftMargin: 20; verticalCenter: time.verticalCenter } onHit: Ui.toggle("history", bar.screen, middle) }

        Row {
            id: far
            anchors { right: parent.right; rightMargin: 14 - bar.side; verticalCenter: parent.verticalCenter }
            spacing: 16
            FocusRing { id: focusing; anchors.verticalCenter: parent.verticalCenter; onClicked: Ui.toggle("control", bar.screen, focusing) }
            Load { anchors.verticalCenter: parent.verticalCenter }
            ChargeSigns { id: charging; anchors.verticalCenter: parent.verticalCenter; onClicked: Ui.toggle("control", bar.screen, charging) }
            UpdateSign { anchors.verticalCenter: parent.verticalCenter }
            Row {
                anchors.verticalCenter: parent.verticalCenter; spacing: 9; visible: tray.count > 0
                Repeater {
                    id: tray; model: SystemTray.items
                    MouseArea {
                        id: item
                        required property var modelData
                        readonly property var own: Unread.of(modelData)
                        width: 18 + (waits.visible ? 5 + waits.implicitWidth : 0); height: 26; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        function menu() { if (modelData.hasMenu) { Ui.menu(modelData, mapToItem(null, width / 2, 0).x, bar.screen) } }
                        onClicked: e => { if (e.button === Qt.RightButton || modelData.onlyMenu) menu(); else if (e.button === Qt.MiddleButton) modelData.secondaryActivate(); else modelData.activate() }
                        Accessible.role: Accessible.Button; Accessible.name: (modelData.tooltipTitle || modelData.title || modelData.id) + (waits.visible && !/\d/.test(modelData.tooltipTitle) ? " (" + waits.text + ")" : ""); Accessible.onPressAction: modelData.onlyMenu ? menu() : modelData.activate()
                        Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: item.own?.sign ?? item.modelData.icon }
                        Text { id: waits; visible: text !== ""; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: item.own?.count || ""; color: Theme.ink; font { pixelSize: 12; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                    }
                }
            }
            LayoutSign { anchors.verticalCenter: parent.verticalCenter }
            Indicators { id: states; anchors.verticalCenter: parent.verticalCenter; onOpened: Ui.toggle("control", bar.screen, states) }
        }
    }
}
