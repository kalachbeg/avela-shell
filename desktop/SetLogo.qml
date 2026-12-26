import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

SetCard {
    icon: "avela-start"; title: T.tr("Mascot"); sub: T.tr("She lives in the system panel, behind the sign at the top left")
    SetLine { visible: SetWho.face !== ""; text: T.tr("Your picture in her place"); sub: T.tr("In the system panel, the calendar and the settings"); SetSwitch { name: T.tr("Your picture in her place"); on: Mascot.photo; onHit: Mascot.set("photo", !on) } }
    SetLine { text: T.tr("Reacts to the day"); sub: T.tr("Sleeps at night, enjoys your music and takes an umbrella when it rains"); SetSwitch { name: T.tr("Reacts to the day"); on: Mascot.lively; onHit: Mascot.set("lively", !on) } }
    SetLine { text: T.tr("Avocado on the dock"); sub: T.tr("A small one sits on the edge and never takes a click"); SetSwitch { name: T.tr("Avocado on the dock"); on: Mascot.dock; onHit: Mascot.set("dock", !on) } }
}
