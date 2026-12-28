import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The sign of the start button: your own system's and Avela's first, those of other systems behind one more click.
SetCard {
    id: card
    readonly property var st: Colours.st
    readonly property var others: st.marks.filter(m => m in st.systems && m !== st.system).sort((a, b) => st.systems[a].localeCompare(st.systems[b]))
    property bool all: false
    icon: "avela-start"; title: T.tr("Start button"); sub: T.tr("The sign in the bar, the dock and the terminal"); visible: st.marks.length > 1
    function drawn(m, coat) { return Theme.home + "/.local/state/avela/marks/" + m + (coat && coat !== "plain" ? "-" + coat : "") + ".svg" }
    function called(m) { return m === "avela" ? "Avela" : m === "own" ? T.tr("Your picture") : st.systems[m === "system" ? st.system : m] ?? "" }

    component Sign: Rectangle {
        id: mk
        required property var modelData
        required property int index
        property bool named: false
        property bool on: card.st.mark === modelData
        property string title: named ? card.called(modelData) : ""
        property string file: card.drawn(modelData, card.st.coat)
        width: 86; height: 86; radius: 18; color: on ? Theme.picked : Qt.alpha(Theme.ink, over.containsMouse ? .1 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
        Behavior on color { Tint {} }
        activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: title || card.called(modelData) || T.tr("Start button") + " " + (index + 1); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: pick()
        Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); Keys.onEnterPressed: pick()
        function pick() { if (!on) Colours.mark(modelData) }
        // drawn for 20 pixels: only two or three times as large it stays sharp
        Icon { x: (parent.width - width) / 2; y: mk.named ? 14 : (parent.height - height) / 2; implicitSize: mk.named ? 40 : 60; name: mk.file }
        Text { visible: mk.named; x: 6; y: 64; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; text: mk.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.ink; font.pixelSize: 12; font.weight: mk.on ? Font.DemiBold : Font.Normal }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mk.pick() }
    }

    Flow {
        Layout.fillWidth: true; spacing: 10
        Repeater { model: card.st.marks.filter(m => !(m in card.st.systems) || !card.all && m === card.st.mark); Sign {} }
    }
    SetSame { command: "avela color mark " + card.st.mark }
    Text { Layout.fillWidth: true; Layout.topMargin: 6; text: T.tr("Made of"); color: Theme.ink; font.pixelSize: 14 }
    Text { Layout.fillWidth: true; Layout.topMargin: -4; text: T.tr("Every one follows your colour, and with it the wallpaper"); color: Theme.dim; font.pixelSize: 12; wrapMode: Text.Wrap }
    Flow {
        id: stuffs; Layout.fillWidth: true; spacing: 10
        readonly property int across: Math.max(2, Math.min(8, Math.floor((width + spacing) / 108)) === 8 ? 8 : Math.min(4, Math.floor((width + spacing) / 108)))
        Repeater {
            model: [["icons", "Like the icons"], ["colour", "Colourful"], ["light", "Bright"], ["dark", "Dark"], ["plain", "Solid"], ["glass", "Glass"], ["ice", "Ice"], ["clear", "See-through"]]
            Sign {
                width: Math.floor((stuffs.width - (stuffs.across - 1) * stuffs.spacing) / stuffs.across); height: 92; named: true
                on: card.st.coat === modelData[0]; title: T.tr(modelData[1]); file: card.drawn(card.st.mark, modelData[0])
                function pick() { if (!on) Colours.coat(modelData[0]) }
            }
        }
    }
    SetSame { command: "avela color coat " + card.st.coat }
    SetLine { visible: card.others.length > 0; text: T.tr("Signs of other systems"); sub: T.tr("%1 of them, from %2 to %3").replace("%1", card.others.length).replace("%2", card.called(card.others[0])).replace("%3", card.called(card.others[card.others.length - 1]))
        SetPill { text: card.all ? T.tr("Hide") : T.tr("Show"); on: card.all; Accessible.name: T.tr("Signs of other systems") + ": " + text; onHit: card.all = !card.all } }
    Flow {
        id: more; visible: card.all; Layout.fillWidth: true; spacing: 10
        readonly property int across: Math.max(2, Math.floor((width + spacing) / 120))
        Repeater { model: card.all ? card.others : []; Sign { named: true; width: Math.floor((more.width - (more.across - 1) * more.spacing) / more.across); height: 92 } }
    }
}
