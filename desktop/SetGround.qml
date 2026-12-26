import QtQuick
import "I18n.js" as T
// Dark or light: the same colours on another ground, for the shell and for the programs.
SetLine {
    icon: "weather-clear-night"; text: T.tr("Dark or light"); sub: T.tr("The same colours on a dark or a light ground.")
    SetChoice { model: [["dark", T.tr("Dark mode")], ["light", T.tr("Light mode")]]; value: Colours.st.ground; onPick: v => Colours.ground(v) }
}
