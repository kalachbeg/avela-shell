import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// Everything about colours, icons and movement, with a small desktop that shows it.
SetPage {
    id: pg
    readonly property var st: Colours.st
    readonly property bool narrow: wide < 560
    readonly property color tint: st.accent || Theme.accent
    readonly property string colourName: st.set ? T.tr(st.set) : st.mode === "auto" ? T.tr("Matches the wallpaper") : st.mode === "custom" ? T.tr("Own colour") : T.tr(st.palette.find(p => Qt.colorEqual(p[0], tint))?.[1] ?? "Palette")
    readonly property string sign: Theme.home + "/.local/state/avela/marks/" + st.mark + tail + ".svg"
    readonly property string tail: st.coat && st.coat !== "plain" ? "-" + st.coat : ""
    Component.onCompleted: Colours.refresh()

    component Fact: RowLayout {
        property string name; property string text
        default property alias picture: spot.data
        spacing: 12; Layout.fillWidth: true
        Rectangle { id: spot; implicitWidth: 40; implicitHeight: 40; radius: 12; color: Qt.alpha(Theme.ink, .07) }
        Column { Layout.fillWidth: true
            Text { width: parent.width; text: parent.parent.name; color: Theme.dim; font.pixelSize: 12; elide: Text.ElideRight }
            Text { width: parent.width; text: parent.parent.text; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight } }
    }
    SetCard { SetGround {} SetMatch {} SetSame { command: "avela color ground " + pg.st.ground } }
    Rectangle {
        Layout.fillWidth: true; radius: 18; implicitHeight: shot.height + 24; border { width: 1; color: Qt.alpha(pg.tint, .22) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(Theme.ink, .055) } GradientStop { position: 1; color: Qt.alpha(pg.tint, .2) } }
        ClippingRectangle {
            id: shot; x: 12; y: 12; width: pg.narrow ? parent.width - 24 : Math.round((parent.width - 24) * .62); height: Math.round(width * 9 / 16); radius: 12; color: Qt.alpha(Theme.ink, .05)
            Accessible.role: Accessible.Graphic; Accessible.name: T.tr("This is how it looks")
            SetDesk { width: parent.width; fine: true; window: true; tint: pg.tint; weather: Prefs.weather; mark: pg.st.mark ? pg.sign : "avela-start" }
        }
        ColumnLayout {
            visible: !pg.narrow; anchors { left: shot.right; leftMargin: 24; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 14
            Text { text: T.tr("This is how it looks"); color: Theme.ink; font.pixelSize: 16; font.weight: Font.DemiBold; Layout.fillWidth: true; wrapMode: Text.Wrap; Layout.bottomMargin: 2 }
            Fact { name: T.tr("Colours"); text: pg.colourName; Rectangle { anchors.centerIn: parent; width: 22; height: 22; radius: 11; color: pg.tint; Behavior on color { Tint { duration: Theme.settle } } } }
            Fact { name: T.tr("Icon style"); text: T.tr({ light: "Bright", dark: "Dark", clear: "Glass", paper: "Paper", line: "Drawing" }[pg.st.style] ?? "Colourful"); Icon { anchors.centerIn: parent; implicitSize: 28; name: "folder" } }
            Fact { name: T.tr("Wallpaper image"); text: Picture.title(Picture.file); ClippingRectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 8; color: "transparent"; Image { anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); asynchronous: true; fillMode: Image.PreserveAspectCrop } } }
        }
    }

    SetCard {
        icon: "preferences-desktop-color"; title: T.tr("Colours"); sub: Colours.matching ? T.tr("Five ways to mix the colours of your wallpaper") : T.tr("Choose one, and how to mix its shades")
        SetAccent { Layout.fillWidth: true }
        SetColours { Layout.fillWidth: true }
        SetSets { Layout.fillWidth: true; brief: pg.narrow; columns: wide < 420 ? 3 : 5 }
        SetSame { command: "avela color tones " + (pg.st.tones || "natural") }
        SetStrength { across: pg.wide }
        SetSame { command: "avela color power " + (pg.st.power ?? 100) }
    }
    ColourParts { Layout.fillWidth: true }
    SetSurfaces {}
    SetCard {
        icon: "preferences-desktop-icons"; title: T.tr("Icon style"); sub: T.tr("Folders take on your colour, programs keep their own."); visible: pg.st.styles.length > 1
        WelcomeIcons { Layout.fillWidth: true; Layout.preferredHeight: pg.narrow ? 440 : 290; lines: pg.narrow ? 3 : 2; across: 4; size: 30; spacing: 10 }
        SetSame { command: "avela color style " + pg.st.style }
    }
    SetSigns {}
    SetBrowsers {}
    SetShare { id: share; onSeen: pg.show(share, true) }
    SetCard { icon: "preferences-desktop-animations"; title: T.tr("Movement"); visible: SetKde.s.ready; SetLine { text: T.tr("Animations"); sub: T.tr("Windows open, close and slide softly"); SetSwitch { name: T.tr("Animations"); on: SetKde.s.animations; onHit: SetKde.set("animations", !on) } }
        SetLine { visible: SetKde.s.animations; text: T.tr("How fast"); SetChoice { model: [[1.5, T.tr("Slow")], [1, T.tr("Medium")], [.6, T.tr("Quick")]]; value: SetKde.s.pace > 1.2 ? 1.5 : SetKde.s.pace < .85 ? .6 : 1; onPick: v => SetKde.set("pace", v) } } }
}
