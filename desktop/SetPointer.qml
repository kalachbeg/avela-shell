import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

// The mouse pointer: which one, and how large. KDE keeps it, so Plasma and Avela show the same.
SetCard {
    id: card
    readonly property string helper: Prefs.folder + "/color/avela-pointer"
    property var themes: []      // [folder, name, picture of the arrow, of the hand, of the one that waits, how many pictures it has side by side, how long each stays]
    property string theme
    property int size: 24
    property bool waits: false      // a newer choice than the one being applied
    icon: "preferences-desktop-cursors"; title: T.tr("Pointer"); sub: T.tr("Avela's own come first; the first wears a leaf in your colour"); visible: themes.length > 0 && theme !== ""
    function pick(name, px) { theme = name; size = px; if (apply.running) waits = true; else apply.exec([helper, "set", theme, String(size)]) }
    Process { id: apply; onExited: if (card.waits) { card.waits = false; card.pick(card.theme, card.size) } }
    Process { running: true; command: [card.helper, "now"]; stdout: StdioCollector { onStreamFinished: { if (apply.running) return; try { const n = JSON.parse(text); card.size = n.size; card.theme = n.theme } catch (e) { console.warn("pointer:", e) } } } }
    Process { id: list; running: true; command: [card.helper, "list"]; stdout: StdioCollector { onStreamFinished: { try { card.themes = JSON.parse(text) } catch (e) { console.warn("pointers:", e) } } } }
    Connections { target: Colours; function onRead() { list.running = true } }      // Avela's own is painted anew with a colour
    Flow {
        id: tiles; Layout.fillWidth: true; spacing: 10
        readonly property int across: Math.max(2, Math.floor((width + spacing) / 126))
        Repeater {
            model: card.themes
            Rectangle {
                id: tile
                required property var modelData
                readonly property bool on: card.theme === modelData[0]
                readonly property string name: T.tr(modelData[1])
                width: Math.floor((tiles.width - (tiles.across - 1) * tiles.spacing) / tiles.across); height: 92; radius: 18; color: on ? Theme.picked : Qt.alpha(Theme.ink, near.containsMouse ? .1 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
                Behavior on color { Tint {} }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Pointer") + ", " + name; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
                Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
                function pick() { if (!on) card.pick(modelData[0], card.size) }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter; y: 14; height: 42; spacing: 14
                    Repeater { model: tile.modelData.slice(2, 4).filter(p => p); Image {      // in the size they were drawn in, or they would blur
                        required property string modelData
                        readonly property bool fine: Screen.devicePixelRatio > 1
                        anchors.verticalCenter: parent.verticalCenter; source: "file://" + modelData + (fine ? "64.png" : "32.png"); width: implicitWidth / (fine ? 2 : 1); height: implicitHeight / (fine ? 2 : 1); smooth: fine } }
                    Item {      // the one that waits: its pictures lie side by side, and it only moves while it is looked at
                        id: busy
                        readonly property bool fine: Screen.devicePixelRatio > 1
                        readonly property int many: Math.max(1, tile.modelData[5])
                        property int at: 0
                        visible: tile.modelData[4] !== ""; anchors.verticalCenter: parent.verticalCenter; width: strip.width / many; height: strip.height; clip: true
                        Image { id: strip; x: -busy.at * busy.width; source: tile.modelData[4] ? "file://" + tile.modelData[4] + (busy.fine ? "64.png" : "32.png") : ""; width: implicitWidth / (busy.fine ? 2 : 1); height: implicitHeight / (busy.fine ? 2 : 1); smooth: busy.fine }
                        Timer { interval: Math.max(16, tile.modelData[6]); repeat: true; running: busy.many > 1 && (near.containsMouse || tile.activeFocus); onTriggered: busy.at = (busy.at + 1) % busy.many; onRunningChanged: if (!running) busy.at = 0 }
                    }
                }
                Text { x: 8; y: 64; width: parent.width - 16; horizontalAlignment: Text.AlignHCenter; text: tile.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 12; font.weight: tile.on ? Font.DemiBold : Font.Normal }
                MouseArea { id: near; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.pick() }
            }
        }
    }
    SetSame { command: { const m = /^Avela-cursors(?:-(\w+))?$/.exec(card.theme); return m ? "avela color pointer " + (m[1] ?? "avela") + " " + card.size : "" } }
    SetLine { text: T.tr("Pointer size"); SetChoice { model: [[24, T.tr("Normal")], [32, T.tr("Large")], [48, T.tr("Very large")]]; value: card.size; onPick: v => card.pick(card.theme, v) } }
}
