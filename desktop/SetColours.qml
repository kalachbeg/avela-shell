import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Ready colours, for when the wallpaper does not decide. Everything else follows from the one chosen.
ColumnLayout {
    id: f
    property bool brief: false      // for little room
    readonly property var st: Colours.st
    spacing: 14; visible: st.mode !== "" && !Colours.matching

    GridLayout {
        Layout.fillWidth: true; columnSpacing: 2; rowSpacing: 4; uniformCellWidths: true; columns: f.width < 480 ? 5 : 10
        Repeater {
            model: f.st.palette
            MouseArea {
                id: sw
                required property var modelData
                readonly property bool current: f.st.mode === "palette" && Qt.colorEqual(f.st.lastPalette || "#000001", modelData[0])
                Layout.fillWidth: true; Layout.preferredWidth: 40; implicitHeight: f.brief ? 44 : 64; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr(modelData[1]); Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true
                Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                onClicked: pick()
                function pick() { if (!current) Colours.choose("palette", modelData[0]) }
                Rectangle { anchors.centerIn: dot; width: 42; height: 42; radius: 21; color: "transparent"; border { width: 2; color: sw.activeFocus ? Theme.ink : sw.modelData[0] } visible: sw.current || sw.activeFocus }
                Rectangle { id: dot; anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 32; height: 32; radius: 16; color: sw.modelData[0]; scale: sw.containsMouse && !sw.current ? 1.1 : 1; Behavior on scale { Glide { duration: Theme.quick } }
                    Icon { anchors.centerIn: parent; implicitSize: 16; name: "checkmark-symbolic"; dark: true; visible: sw.current } }
                Text { visible: !f.brief; anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: T.tr(sw.modelData[1]); color: sw.current ? Theme.ink : Theme.dim; font.pixelSize: 11 }
            }
        }
    }
}
