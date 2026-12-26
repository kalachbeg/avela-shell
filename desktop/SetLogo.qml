import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

SetCard {
    icon: "avela-start"; title: T.tr("Logo"); sub: T.tr("It lives in the system panel, behind the sign at the top left")
    SetLine { visible: SetWho.face !== ""; text: T.tr("Your picture in its place"); sub: T.tr("In the system panel, the calendar and the settings"); SetSwitch { name: T.tr("Your picture in its place"); on: Mood.photo; onHit: Mood.set("photo", !on) } }
    SetLine { text: T.tr("Reacts to the day"); sub: T.tr("Rests at night, livens up with your music and turns red when the battery is low"); SetSwitch { name: T.tr("Reacts to the day"); on: Mood.lively; onHit: Mood.set("lively", !on) } }
    SetLine { text: T.tr("Logo on the dock"); sub: T.tr("A small one sits on the edge and never takes a click"); SetSwitch { name: T.tr("Logo on the dock"); on: Mood.dock; onHit: Mood.set("dock", !on) } }
}
