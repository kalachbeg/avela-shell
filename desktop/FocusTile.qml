import "I18n.js" as T
// One click ends it at once.
MoodTile {
    icon: "chronometer"; title: T.tr("Focus"); on: Focus.on
    sub: Focus.on ? (Focus.quiet ? "" : T.tr("Break") + " · ") + Focus.minutesLeft + " " + T.tr("min left") : T.tr("Time without messages")
    onToggled: if (Focus.on) Focus.stop(); else Focus.asked = !Focus.asked
}
