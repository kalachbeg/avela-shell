import "I18n.js" as T
MoodTile {
    icon: "input-gaming-symbolic"; title: T.tr("Game mode"); on: Game.on
    sub: Game.on ? Game.hand ? T.tr("On") : Game.name || T.tr("On") : Game.auto ? T.tr("Comes with a game") : T.tr("Off")
    onToggled: Game.press()
}
