import QtQuick
import Quickshell
import "I18n.js" as T
// A small picture of the desktop as it is now: wallpaper, bar, dock, and a window when wanted.
Item {
    id: desk
    property color tint: Theme.accent
    property string bar: Prefs.bar
    property string dock: Prefs.dock
    property string weather: "off"
    property string mark: "avela-start"
    property bool window: false
    property bool filled: false      // the window takes the whole screen
    property color warm: "transparent"
    property bool fine: false      // for the large picture
    property url picture: Picture.source
    readonly property real u: width / 480 * (fine ? 1 : 1.5)
    implicitHeight: width * 9 / 16
    Behavior on tint { Tint { duration: Theme.settle } }

    Image { anchors.fill: parent; source: desk.picture; sourceSize: Qt.size(desk.fine ? 960 : 480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
    Rectangle { anchors.fill: parent; visible: desk.weather !== "off" && !desk.fine; color: "#38000000" }      // so that it shows on a light picture too
    Repeater {      // always the same places, so nothing jumps
        model: desk.weather === "off" ? 0 : 22
        Rectangle {
            required property int index
            readonly property bool rain: desk.weather === "rain"
            readonly property real size: 1 + index * 7 % 5 / 4
            x: (index * 61 + 17) % 100 / 100 * desk.width; y: (index * 37 + 11) % 100 / 100 * desk.height
            width: (rain ? 1 : 2.4 * size) * desk.u; height: rain ? 13 * size * desk.u : width; radius: width / 2; rotation: rain ? 6 : 0; color: rain ? "#dfe8ee" : "#f4f6f8"; opacity: rain ? .65 : .9
        }
    }
    component Pane: Rectangle { color: Qt.alpha(Theme.base, Theme.over(.93)); border { width: 1; color: Theme.edge } Grain { anchors.fill: parent; radius: parent.radius } }

    Pane {      // a window
        visible: desk.window || desk.filled; radius: (desk.filled ? 0 : 7) * desk.u; clip: true
        x: desk.filled ? 0 : 112 * desk.u; y: desk.filled ? 0 : 52 * desk.u; width: desk.filled ? parent.width : 256 * desk.u; height: desk.filled ? parent.height : 154 * desk.u
        Rectangle { x: 1; y: 1; width: 70 * desk.u; height: parent.height - 2; topLeftRadius: parent.radius; bottomLeftRadius: parent.radius; color: Qt.alpha(Theme.ink, .05) }
        Column {
            x: 8 * desk.u; y: (desk.filled ? 30 : 22) * desk.u; spacing: 5 * desk.u
            Repeater { model: [38, 46, 30, 42, 34]; Rectangle { required property int modelData; required property int index; width: 56 * desk.u; height: 11 * desk.u; radius: 4 * desk.u; color: index === 1 ? Qt.alpha(desk.tint, .4) : "transparent"
                Rectangle { x: 5 * desk.u; anchors.verticalCenter: parent.verticalCenter; width: parent.modelData * desk.u; height: 3 * desk.u; radius: height / 2; color: Qt.alpha(Theme.ink, parent.index === 1 ? .9 : .4) } } }
        }
        Row { anchors { right: parent.right; rightMargin: 8 * desk.u } y: (desk.filled ? 22 : 7) * desk.u; spacing: 5 * desk.u; Repeater { model: 3; Rectangle { required property int index; width: 5 * desk.u; height: width; radius: width / 2; color: index === 2 ? desk.tint : Qt.alpha(Theme.ink, .35) } } }
        Grid {
            visible: desk.fine; x: 84 * desk.u; y: 24 * desk.u; columns: 4; columnSpacing: 13 * desk.u; rowSpacing: 9 * desk.u
            Repeater {
                model: desk.fine ? ["folder", "image-x-generic", "folder-download", "audio-x-generic", "folder-pictures", "text-x-generic", "utilities-terminal", "folder-music"] : []
                Column { required property string modelData; spacing: 4 * desk.u
                    Icon { implicitSize: Math.round(28 * desk.u); name: parent.modelData }
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 22 * desk.u; height: 2.5 * desk.u; radius: height / 2; color: Qt.alpha(Theme.ink, .4) } }
            }
        }
        Row {
            visible: desk.fine; x: 84 * desk.u; anchors { bottom: parent.bottom; bottomMargin: 10 * desk.u } spacing: 8 * desk.u
            Rectangle { width: 46 * desk.u; height: 14 * desk.u; radius: height / 2; color: desk.tint; Rectangle { anchors.centerIn: parent; width: 24 * desk.u; height: 3 * desk.u; radius: height / 2; color: Theme.dark } }
            Rectangle { width: 26 * desk.u; height: 14 * desk.u; radius: height / 2; color: Qt.alpha(desk.tint, .9); Rectangle { x: parent.width - width - 2 * desk.u; anchors.verticalCenter: parent.verticalCenter; width: 10 * desk.u; height: width; radius: width / 2; color: Theme.dark } }
            Rectangle { width: 66 * desk.u; height: 5 * desk.u; radius: height / 2; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(Theme.ink, .15); Rectangle { width: parent.width * .6; height: parent.height; radius: height / 2; color: desk.tint } }
        }
    }
    Pane {      // a terminal over its corner
        id: term
        readonly property color line: Colours.st.parts?.terminal || Colours.st.follow?.terminal || desk.tint
        visible: desk.window && desk.fine; radius: 6 * desk.u; x: 296 * desk.u; y: 132 * desk.u; width: 136 * desk.u; height: 82 * desk.u; color: Qt.darker(Theme.base, 1.35)
        Row { anchors { right: parent.right; rightMargin: 6 * desk.u } y: 6 * desk.u; spacing: 4 * desk.u; Repeater { model: 3; Rectangle { required property int index; width: 4 * desk.u; height: width; radius: width / 2; color: index === 2 ? desk.tint : Qt.alpha(Theme.ink, .35) } } }
        Column {
            x: 9 * desk.u; y: 18 * desk.u; spacing: 6 * desk.u
            Repeater { model: [[14, 34], [48, 30], [30, 54], [14, 0]]
                Row { id: said; required property var modelData; required property int index; readonly property bool ask: index % 3 === 0; spacing: 5 * desk.u
                    Text { visible: said.ask; text: "\u203a"; color: term.line; font.pixelSize: Math.max(6, 10 * desk.u); font.weight: Font.Bold; height: 5 * desk.u; verticalAlignment: Text.AlignVCenter }
                    Rectangle { visible: !said.ask; anchors.verticalCenter: parent.verticalCenter; width: said.modelData[0] * desk.u; height: 3 * desk.u; radius: height / 2; color: Colours.st.parts?.folders || Colours.st.follow?.folders || desk.tint }
                    Rectangle { visible: said.index < 3; anchors.verticalCenter: parent.verticalCenter; width: said.modelData[1] * desk.u; height: 3 * desk.u; radius: height / 2; color: Qt.alpha(Theme.ink, .6) }
                    Rectangle { visible: said.index === 3; anchors.verticalCenter: parent.verticalCenter; width: 5 * desk.u; height: 9 * desk.u; color: term.line } } }
        }
    }
    Pane {      // the bar
        x: 5 * desk.u; width: parent.width - 2 * x; height: 15 * desk.u; radius: 5 * desk.u; y: (desk.bar === "hidden" ? -10 : 5) * desk.u
        Behavior on y { Glide {} }
        Row {
            x: 5 * desk.u; anchors.verticalCenter: parent.verticalCenter; spacing: 5 * desk.u
            Icon { implicitSize: Math.round(10 * desk.u); name: desk.mark; fallback: "avela-start" }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 14 * desk.u; height: 4 * desk.u; radius: height / 2; color: desk.tint }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 4 * desk.u; height: width; radius: height / 2; color: Qt.alpha(Theme.ink, .5) }
        }
        Text { anchors.centerIn: parent; text: Qt.locale().toString(new Date(), Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: Math.max(5, 8 * desk.u); font.weight: Font.DemiBold }
        Row { anchors { right: parent.right; rightMargin: 7 * desk.u; verticalCenter: parent.verticalCenter } spacing: 4 * desk.u; Repeater { model: 3; Rectangle { width: 5 * desk.u; height: width; radius: width / 2; color: Qt.alpha(Theme.ink, .6) } } }
    }
    Pane {      // the dock
        anchors.horizontalCenter: parent.horizontalCenter; width: icons.width + 12 * desk.u; height: 24 * desk.u; radius: 7 * desk.u
        y: parent.height - (desk.dock === "hidden" ? 5 : desk.filled && desk.dock === "away" ? 13 : 29) * desk.u
        Behavior on y { Glide {} }
        Row {
            id: icons; anchors.centerIn: parent; spacing: 6 * desk.u
            Icon { implicitSize: Math.round(16 * desk.u); name: desk.mark; fallback: "avela-start" }
            Repeater {
                model: ScriptModel { values: Pins.ids.slice(0, 5).map(id => DesktopEntries.applications.values.find(a => a.id === id)?.icon || id) }
                Icon { required property string modelData; implicitSize: Math.round(16 * desk.u); name: modelData; fallback: "avela-start" }
            }
        }
    }
    Rectangle { anchors.fill: parent; color: desk.warm; Behavior on color { Tint {} } }
}
