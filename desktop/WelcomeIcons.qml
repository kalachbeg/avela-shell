import QtQuick
import Quickshell.Io
import "I18n.js" as T

// The packs of icons, each with a few of its own.
Item {
    id: f
    readonly property var st: Colours.st
    property real spacing: 14
    property int lines: 1       // the styles in so many rows; a grid of its own, the ready one never came to rest with pictures that follow its width
    readonly property int columns: Math.max(1, Math.ceil(st.styles.length / lines))
    property int across: 2      // pictures side by side, and their size where there is room for it
    property int size: 48
    Repeater {
        model: [["normal", T.tr("Colourful"), T.tr("Each in its own colours")], ["light", T.tr("Bright"), T.tr("Colours on white")], ["dark", T.tr("Dark"), T.tr("Colours on black")], ["clear", T.tr("Smooth glass"), T.tr("Clear with round edges")], ["sharp", T.tr("Sharp glass"), T.tr("Clear in small steps")], ["line", T.tr("Drawing"), T.tr("Clear without a tile")]].filter(s => f.st.styles.includes(s[0]))
        Rectangle {
            id: one
            required property var modelData
            required property int index
            readonly property bool on: f.st.style === modelData[0]
            x: index % f.columns * (width + f.spacing); y: Math.floor(index / f.columns) * (height + f.spacing)
            width: (f.width - f.spacing * (f.columns - 1)) / f.columns; height: Math.min((f.height - f.spacing * (f.lines - 1)) / f.lines - 4, 270); radius: 22
            readonly property int fit: Math.min(f.size, (width - 24 - (f.size > 40 ? 14 : 9) * (f.across - 1)) / f.across)
            color: Qt.alpha(on ? Theme.accent : Theme.ink, on ? .15 : over.containsMouse ? .09 : .05); border { width: activeFocus || on ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
            Behavior on color { Tint {} }
            activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: modelData[1] + ", " + modelData[2]; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
            Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
            function pick() { if (!on) Colours.style(modelData[0]) }
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter; y: Math.round((parent.height - 74 - height) / 2) + 6; columns: f.across; spacing: f.size > 40 ? 14 : 9; scale: over.pressed ? .96 : 1; Behavior on scale { Glide {} }
                Repeater {
                    model: ["org.kde.dolphin", "firefox", "steam", "preferences-avela-look"].map(n => `brands/%/${one.fit > 32 ? "mid" : "dock"}/${n}`)
                    Image {
                        id: pic
                        required property string modelData
                        width: one.fit; height: one.fit; sourceSize: Qt.size(width, height); asynchronous: true; cache: false; retainWhileLoading: true
                        source: `file://${Theme.home}/.local/share/avela/icons/${modelData.replace("%", one.modelData[0])}.svg`
                    }
                }
            }
            Text { id: name; x: 16; anchors { bottom: sub.top; bottomMargin: 3 } width: parent.width - 54; elide: Text.ElideRight; text: one.modelData[1]; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
            Text { id: sub; x: 16; anchors { bottom: parent.bottom; bottomMargin: 16 } width: parent.width - 28; elide: Text.ElideRight; text: one.modelData[2]; color: Theme.dim; font.pixelSize: 12 }
            Rectangle { visible: one.on; anchors { right: parent.right; rightMargin: 14; verticalCenter: name.verticalCenter } width: 22; height: 22; radius: 11; color: Theme.solid; Icon { anchors.centerIn: parent; implicitSize: 13; name: "checkmark-symbolic"; dark: true } }
            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.pick() }
        }
    }
}
