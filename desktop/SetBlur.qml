import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// How soft everything behind glass is. KWin knows one strength for all windows.
SetLine {
    id: line
    property real across: width      // of the card, so that all its sliders are as long
    property real strength: Prefs.blur || (Theme.material.kind === "clear" ? 6 : 10)
    text: T.tr("Blur"); sub: T.tr("The same for all windows")
    Timer { id: soon; interval: 250; onTriggered: Prefs.set("blur", Math.round(line.strength)) }
    Component.onDestruction: if (soon.running) Prefs.set("blur", Math.round(strength))
    SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, line.across * .42); name: T.tr("Blur"); value: (line.strength - 1) / 14; onMoved: v => { line.strength = 1 + v * 14; soon.restart() } }
}
