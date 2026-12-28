import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Bar, dock, weather, evening light and messages.
SetPage {
    id: pg
    readonly property int cols: wide < 480 ? 2 : 3
    component Tiles: GridLayout { Layout.fillWidth: true; columns: pg.cols; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true }

    SetArrange {}
    SetCard { icon: "preferences-desktop-plasma"; title: T.tr("Top bar"); sub: T.tr("Makes way when a window fills the screen. Rest the pointer at the top edge and it comes, and the window moves down for it.")
        Tiles { columns: 3; Repeater { model: [["full", T.tr("Always")], ["away", T.tr("Makes way")], ["hidden", T.tr("Hidden")]]; SetTile {
            id: edge; required property var modelData
            group: T.tr("Top bar"); text: modelData[1]; on: Prefs.bar === modelData[0]; tall: 76; onHit: Prefs.set("bar", modelData[0])
            SetDesk { width: parent.width; bar: edge.modelData[0]; filled: bar === "away" } } } }
        SetSame { command: "avela bar " + Prefs.bar } }
    SetCard { icon: "avela-start"; title: T.tr("Dock"); sub: T.tr("Makes way when a window needs the space. The screen edge brings it back.")
        Tiles { columns: 3; Repeater { model: [["always", T.tr("Always")], ["away", T.tr("Makes way")], ["hidden", T.tr("Hidden")]]; SetTile {
            id: way; required property var modelData
            group: T.tr("Dock"); text: modelData[1]; on: Prefs.dock === modelData[0]; tall: 76; onHit: Prefs.set("dock", modelData[0])
            SetDesk { width: parent.width; anchors.bottom: parent.bottom; dock: way.modelData[0]; filled: dock === "away" } } } }
        SetSame { command: "avela dock " + Prefs.dock }
        SetLine { text: T.tr("Window previews"); sub: T.tr("When the pointer rests on a program in the dock"); SetSwitch { name: T.tr("Window previews"); on: Prefs.previews; onHit: Prefs.set("previews", !on) } }
        SetLine { text: T.tr("Magnifier"); sub: T.tr("Icons in the dock grow under the pointer"); SetSwitch { name: T.tr("Magnifier"); on: Prefs.magnify; onHit: Prefs.set("magnify", !on) } }
        SetLine { text: T.tr("Programs in the dock"); sub: T.tr("Click one to take it out"); SetPill { text: T.tr("Add"); on: more.open; onHit: { more.open = !more.open; if (more.open) { find.text = ""; find.input.forceActiveFocus() } } } }
        Flow {
            Layout.fillWidth: true; spacing: 8
            Repeater {
                model: ScriptModel { values: Pins.ids }
                Rectangle {
                    id: pin; required property string modelData
                    readonly property var app: DesktopEntries.applications.values.find(a => a.id === modelData) ?? null
                    visible: app !== null; width: 58; height: 58; radius: 14; color: Qt.alpha(Theme.ink, over.containsMouse ? .13 : .06); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: T.tr("Remove from dock") + ": " + (app?.name ?? modelData); Accessible.focusable: true; Accessible.onPressAction: Pins.toggle(modelData)
                    Keys.onSpacePressed: Pins.toggle(modelData); Keys.onReturnPressed: Pins.toggle(modelData); Keys.onDeletePressed: Pins.toggle(modelData)
                    Icon { anchors.centerIn: parent; implicitSize: 36; name: pin.app?.icon ?? ""; opacity: over.containsMouse || pin.activeFocus ? .45 : 1; Behavior on opacity { Glide { duration: Theme.quick } } }
                    Rectangle { visible: over.containsMouse || pin.activeFocus; anchors.centerIn: parent; width: 26; height: 26; radius: 13; color: Qt.alpha(Theme.base, .92); Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic" } }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Pins.toggle(pin.modelData) }
                }
            }
        }
        SetField { id: find; visible: more.open; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: more.open = false; onAccepted: if (text && more.count) { Pins.toggle(more.model[0].id); text = "" } }
        Text { visible: more.open && more.count === 0; text: T.tr("No results"); color: Theme.dim; font.pixelSize: 13 }
        ListView {
            id: more; property bool open: false
            visible: open && count > 0; Layout.fillWidth: true; implicitHeight: Math.min(230, contentHeight); clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
            model: open ? (find.text.trim() ? Search.find(find.text) : Search.all).filter(a => !Pins.ids.includes(a.id)) : []
            delegate: SetRow { required property var modelData; width: ListView.view.width; link: true; icon: modelData.icon; text: modelData.name; onHit: Pins.toggle(modelData.id) }
        }
    }
    SetTiles {}
    SetGlow {}
    SetCard { SetLine { icon: "user-desktop"; text: T.tr("Icons on the desktop"); sub: T.tr("The files and programs in your desktop folder"); SetSwitch { name: T.tr("Icons on the desktop"); on: Prefs.icons; onHit: Prefs.set("icons", !on) } } }
    SetWidgets {}
    SetCard { icon: "weather"; title: T.tr("Weather on the desktop"); sub: T.tr("Falls quietly behind the windows")
        Tiles { columns: 3; Repeater { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]; SetTile {
            id: sky; required property var modelData
            group: T.tr("Weather on the desktop"); text: modelData[1]; on: Prefs.weather === modelData[0]; onHit: Prefs.set("weather", modelData[0])
            SetDesk { width: parent.width; anchors.verticalCenter: parent.verticalCenter; weather: sky.modelData[0]; bar: "hidden"; dock: "hidden" } } } }
        SetSame { command: "avela weather " + Prefs.weather }
        SetLine { visible: Prefs.weather !== "off"; text: T.tr("Strength"); SetChoice { model: [["light", T.tr("Light")], ["normal", T.tr("Medium")], ["heavy", T.tr("Strong")]]; value: Prefs.fall; onPick: v => Prefs.set("fall", v) } } }
    SetCard { icon: "redshift-status-on"; title: T.tr("Night light"); sub: Night.evening ? T.tr("Warmer colours from dusk to dawn") : T.tr("Warmer colours, all day")
        corner: SetSwitch { name: T.tr("Night light"); on: Prefs.night; onHit: Prefs.set("night", !on) }
        SetLine { text: T.tr("When"); SetPill { text: T.tr("In the evening"); on: Night.evening; onHit: Night.set("evening", true) } SetPill { text: T.tr("Always"); on: !Night.evening; onHit: Night.set("evening", false) } }
        Tiles { columns: 3; Repeater { model: [["light", T.tr("Light"), "#ff9a3c", .1], ["medium", T.tr("Medium"), "#ff9a3c", .2], ["strong", T.tr("Strong"), "#ff8a28", .32]]; SetTile {
            id: glow; required property var modelData
            group: T.tr("Night light"); text: modelData[1]; on: Prefs.warmth === modelData[0]; opacity: Prefs.night ? 1 : .55; tall: 76; onHit: Prefs.set("warmth", modelData[0])
            Behavior on opacity { Glide { duration: Theme.quick } }
            SetDesk { width: parent.width; anchors.verticalCenter: parent.verticalCenter; bar: "hidden"; dock: "hidden"; warm: Qt.alpha(glow.modelData[2], glow.modelData[3]) } } } } }
    SetCard { icon: "preferences-desktop-notification-bell"; title: T.tr("Notifications")
        SetLine { text: T.tr("Do not disturb"); sub: T.tr("No messages appear until you turn it off"); SetSwitch { name: T.tr("Do not disturb"); on: Prefs.quiet; onHit: Prefs.set("quiet", !on) } } }
    SetCard { icon: "preferences-system-windows"; title: T.tr("Windows"); visible: SetKde.s.ready
        SetLine { text: T.tr("Window buttons"); sub: T.tr("Close, minimise and maximise"); SetChoice { model: [["left", T.tr("Left")], ["right", T.tr("Right")]]; value: SetKde.s.buttons; onPick: v => SetKde.set("buttons", v) } } }
    SetClock {}
    SetCard { icon: "weather-few-clouds"; title: T.tr("Weather in the calendar"); sub: T.tr("The clock in the bar opens it")
        SetLine { visible: !!Forecast.town; icon: "mark-location"; text: Forecast.town?.name ?? ""; sub: Forecast.town?.area ?? ""; SetPill { text: T.tr("Remove"); onHit: Forecast.forget() } SetPill { text: T.tr("Change"); on: town.open; onHit: { town.open = !town.open; if (town.open) { town.start(); town.focusField() } } } }
        SetLine { visible: !!Forecast.town; text: T.tr("Show beside the clock"); SetSwitch { name: T.tr("Show beside the clock"); on: Forecast.bar; onHit: Forecast.setBar(!Forecast.bar) } }
        Text { visible: !Forecast.town; Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("Which town? The name and the place you pick go to Open-Meteo, nothing else."); color: Theme.dim; font.pixelSize: 12 }
        ForecastTown { id: town; property bool open: false; visible: !Forecast.town || open; Layout.fillWidth: true; implicitHeight: list.length ? 46 + list.length * 46 : Forecast.asked || Forecast.problem ? 76 : 38; onPicked: open = false }
    }
    SetReadText {}
    SetFocus {}
    SetGame {}
    SetLogo {}
    SetCard { SetLine { icon: "avela-start"; text: T.tr("Welcome"); sub: T.tr("The first steps once more: look, keyboard, desktop and programs"); SetPill { text: T.tr("Show it"); onHit: Quickshell.execDetached(["quickshell", "ipc", "-p", Prefs.folder + "/desktop/shell.qml", "call", "ui", "toggle", "welcome"]) } } }
}
