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
    SetCard { SetGround {} SetMatch {} }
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
            Fact { name: T.tr("Icon style"); text: T.tr({ light: "Bright", dark: "Dark", clear: "Smooth glass", sharp: "Sharp glass", line: "Drawing" }[pg.st.style] ?? "Colourful"); Icon { anchors.centerIn: parent; implicitSize: 28; name: "folder" } }
            Fact { name: T.tr("Wallpaper image"); text: Picture.title(Picture.file); ClippingRectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 8; color: "transparent"; Image { anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); asynchronous: true; fillMode: Image.PreserveAspectCrop } } }
        }
    }

    SetCard {
        icon: "preferences-desktop-color"; title: T.tr("Colours"); sub: Colours.matching ? T.tr("Five ways to mix the colours of your wallpaper") : T.tr("Choose one, and how to mix its shades")
        SetColours { Layout.fillWidth: true }
        SetSets { Layout.fillWidth: true; brief: pg.narrow; columns: wide < 420 ? 3 : 5 }
    }
    ColourParts { Layout.fillWidth: true }
    SetSurfaces {}
    SetCard {
        icon: "preferences-desktop-icons"; title: T.tr("Icon style"); sub: T.tr("Folders take on your colour, programs keep their own."); visible: pg.st.styles.length > 1
        WelcomeIcons { Layout.fillWidth: true; Layout.preferredHeight: pg.narrow ? 440 : 290; lines: pg.narrow ? 3 : 2; across: 4; size: 30; spacing: 10 }
    }
    SetCard { icon: "avela-start"; title: T.tr("Start button"); sub: T.tr("The sign in the bar and in the dock"); visible: pg.st.marks.length > 1
        SetLine { text: T.tr("Made of"); sub: T.tr("Glass and ice let what lies behind shine through")
            Repeater { model: [["plain", "Solid"], ["glass", "Glass"], ["ice", "Ice"], ["clear", "See-through"]]; SetPill { required property var modelData; text: T.tr(modelData[1]); on: pg.st.coat === modelData[0]; onHit: Colours.coat(modelData[0]) } } }
        Flow {
            Layout.fillWidth: true; spacing: 10
            Repeater {
                model: pg.st.marks
                Rectangle {
                    id: mk
                    required property string modelData
                    required property int index
                    readonly property bool on: pg.st.mark === modelData
                    width: 86; height: 86; radius: 18; color: on ? Qt.alpha(Theme.accent, .15) : Qt.alpha(Theme.ink, over.containsMouse ? .1 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
                    Behavior on color { Tint {} }
                    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Start button") + " " + (index + 1); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
                    Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                    function pick() { if (!on) Colours.mark(modelData) }
                    Icon { anchors.centerIn: parent; implicitSize: 52; name: Theme.home + "/.local/state/avela/marks/" + mk.modelData + pg.tail + ".svg"; scale: over.containsMouse ? 1.08 : 1; Behavior on scale { Glide {} } }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mk.pick() }
                }
            }
        }
    }
    SetShare { id: share; onSeen: pg.show(share, true) }
    SetCard { icon: "preferences-desktop-animations"; title: T.tr("Movement"); visible: SetKde.s.ready; SetLine { text: T.tr("Animations"); sub: T.tr("Windows open, close and slide softly"); SetSwitch { name: T.tr("Animations"); on: SetKde.s.animations; onHit: SetKde.set("animations", !on) } } }
}
