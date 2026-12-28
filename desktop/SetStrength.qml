import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// How strong the colours are, whatever they were mixed from.
SetLine {
    id: line
    property real across: 500
    property int now: Colours.st.power ?? 100
    visible: Colours.st.mode !== ""; text: T.tr("Strength of the colours"); sub: T.tr("From pale to very strong. 100% is as strong as in the picture.")
    Timer { id: soon; interval: 220; onTriggered: Colours.power(line.now) }
    Connections { target: Colours; function onStChanged() { if (!soon.running && !slide.held) line.now = Colours.st.power ?? 100 } }
    SetSlide { id: slide; Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, line.across * .42); name: line.text; label: line.now + "%"; value: line.now / 200; by: .05; onMoved: v => { line.now = Math.abs(v - .5) < .025 ? 100 : Math.round(v * 40) * 5; soon.restart() } }
}
