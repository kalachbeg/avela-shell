import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

SetCard {
    icon: "clock"; title: T.tr("Focus"); sub: T.tr("Messages wait meanwhile.")
    corner: SetPill { text: Focus.on ? T.tr("Stop") : T.tr("Start"); Accessible.name: text + ": " + T.tr("Focus"); on: Focus.on; onHit: Focus.on ? Focus.stop() : Focus.start(Focus.length) }
    SetLine { text: T.tr("Break afterwards"); sub: T.tr("5 minutes, or 10 after a long time"); SetSwitch { name: T.tr("Break afterwards"); on: Focus.rest; onHit: Focus.set("rest", !on) } }
    SetLine { text: T.tr("Sound at the end"); SetSwitch { name: T.tr("Sound at the end"); on: Focus.sound; onHit: Focus.set("sound", !on) } }
    SetLine { text: T.tr("Focused today"); sub: T.tr("Kept on this computer only"); Text { text: Focus.minutes + " " + T.tr("min"); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold } SetPill { text: T.tr("Clear"); usable: Focus.minutes > 0; onHit: Focus.clear() } }
}
