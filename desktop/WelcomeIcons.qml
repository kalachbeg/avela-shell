import QtQuick
import Quickshell.Io
import "I18n.js" as T

// The styles of icons, each with a few of its own icons in the colour that was chosen.
Item {
    id: f
    readonly property var st: Colours.st
    property real spacing: 14
    property int lines: 1       // the styles in so many rows; a grid of its own, the ready one never came to rest with pictures that follow its width
    readonly property int columns: Math.max(1, Math.ceil(st.styles.length / lines))
    property int across: 2      // pictures side by side, and their size where there is room for it
    property int size: 62
    // The drawings wait in shades of brown, the colour engine turns them. This does the same for the pictures here.
    readonly property color tone: st.parts?.folders ?? (Qt.colorEqual(st.accent || "#c6c452", "#c6c452") ? "#9cb44a" : st.accent)
    readonly property var browns: /#(a88560|b28d66|866a4d|ad8a65|86694d|c4a27c|5f4a37|d3b492|ba9976|d1b08d|b08b63|b99773|c3a788|cba781|c0a281)/gi
    function toned(svg) {
        const from = Qt.color("#d3b492"), k = Math.min(1.75, tone.hslSaturation / from.hslSaturation), l = Math.max(-.2, Math.min(.12, (tone.hslLightness - from.hslLightness) * .7))
        return svg.replace(browns, m => { const c = Qt.color(m); return Qt.hsla((c.hslHue + tone.hslHue - from.hslHue + 1) % 1, Math.min(1, c.hslSaturation * k), Math.max(.06, Math.min(.94, c.hslLightness + l)), 1).toString() })
    }
    Repeater {
        model: [["gloss", T.tr("Glossy"), T.tr("With light and shadow")], ["glass", T.tr("Glass"), T.tr("Like frosted glass")], ["drawn", T.tr("Hand-drawn"), T.tr("Like in a picture book")], ["matte", T.tr("Matte"), T.tr("Quiet and simple")]].filter(s => f.st.styles.includes(s[0]))
        Rectangle {
            id: one
            required property var modelData
            required property int index
            readonly property bool on: f.st.style === modelData[0]
            x: index % f.columns * (width + f.spacing); y: Math.floor(index / f.columns) * (height + f.spacing)
            width: (f.width - f.spacing * (f.columns - 1)) / f.columns; height: Math.min((f.height - f.spacing * (f.lines - 1)) / f.lines - 4, 270); radius: 22
            readonly property int fit: Math.min(f.size, (width - 24 - (f.size > 50 ? 14 : 9) * (f.across - 1)) / f.across)
            color: Qt.alpha(on ? Theme.accent : Theme.ink, on ? .15 : over.containsMouse ? .09 : .05); border { width: activeFocus || on ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
            Behavior on color { Tint {} }
            activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: modelData[1] + ", " + modelData[2]; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
            Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
            function pick() { if (!on) Colours.style(modelData[0]) }
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter; y: Math.round((parent.height - 74 - height) / 2) + 6; columns: f.across; spacing: f.size > 50 ? 14 : 9; scale: over.pressed ? .96 : 1; Behavior on scale { Glide {} }
                Repeater {
                    model: ["places/scalable/folder", "apps/scalable/utilities-terminal", "mimes/scalable/image-x-generic", "places/scalable/user-trash"]
                    Image {
                        id: pic
                        required property string modelData
                        readonly property bool raw: one.modelData[0] !== "matte"
                        width: one.fit; height: one.fit; sourceSize: Qt.size(124, 124); mipmap: true; asynchronous: true; retainWhileLoading: true
                        source: { const t = file.text(); return t ? "data:image/svg+xml;utf8," + encodeURIComponent(raw ? f.toned(t) : t) : "" }
                        FileView { id: file; printErrors: false; path: pic.raw ? `${Theme.home}/.local/share/avela/icons/styles/${one.modelData[0]}/masters/${pic.modelData}.svg` : `${Theme.home}/.local/share/icons/Avela/${pic.modelData}.svg`; watchChanges: !pic.raw; onFileChanged: reload() }
                    }
                }
            }
            Text { id: name; x: 16; anchors { bottom: sub.top; bottomMargin: 3 } width: parent.width - 54; elide: Text.ElideRight; text: one.modelData[1]; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
            Text { id: sub; x: 16; anchors { bottom: parent.bottom; bottomMargin: 16 } width: parent.width - 28; elide: Text.ElideRight; text: one.modelData[2]; color: Theme.dim; font.pixelSize: 12 }
            Rectangle { visible: one.on; anchors { right: parent.right; rightMargin: 14; verticalCenter: name.verticalCenter } width: 22; height: 22; radius: 11; color: Theme.fill; Icon { anchors.centerIn: parent; implicitSize: 13; name: "checkmark-symbolic"; dark: true } }
            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.pick() }
        }
    }
}
