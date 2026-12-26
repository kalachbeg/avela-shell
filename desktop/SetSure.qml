import QtQuick
import "I18n.js" as T
// A button that takes something away: the first click asks, the second one does it.
SetPill {
    id: sure
    property string word: T.tr("Remove")
    property bool armed: false
    property real since: 0
    signal done()
    text: armed ? T.tr("Click again") : word; on: armed
    onHit: if (!armed) { armed = true; since = Date.now(); back.restart() } else if (Date.now() - since > 450) { armed = false; done() }      // a double click is not an answer
    onActiveFocusChanged: if (!activeFocus) armed = false
    Timer { id: back; interval: 4000; onTriggered: sure.armed = false }
}
