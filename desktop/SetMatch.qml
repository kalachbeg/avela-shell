import QtQuick
import "I18n.js" as T
// The one switch that does it all: the whole desktop wears the colours of the wallpaper.
SetLine {
    icon: "preferences-desktop-wallpaper"; text: T.tr("Match the wallpaper")
    sub: Colours.matching ? T.tr("Folders, windows, icons and the terminal wear its colours.") : T.tr("Off: you choose the colour, everything wears its shades.")
    SetSwitch { name: T.tr("Match the wallpaper"); usable: Colours.st.mode !== ""; on: Colours.matching; onHit: Colours.match(!on) }
}
