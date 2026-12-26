import QtQuick
import "I18n.js" as T

// Time to work in peace, the same one as in the control panel: a click starts it with the length used last.
Widget {
    id: me
    readonly property bool runs: Focus.on && !sample
    readonly property bool asks: seen && runs
    onAsksChanged: Focus.near += asks ? 1 : -1
    Component.onDestruction: if (asks) Focus.near--
    readonly property string title: runs ? Focus.clock : Focus.length + " " + T.tr("min")
    readonly property string note: runs ? T.tr(!Focus.quiet ? "Break" : Focus.done < .35 ? "The avocado is still hard" : Focus.done < .8 ? "It is getting softer" : "Nearly ripe") : Focus.minutes && !sample ? T.tr("Today") + ": " + Focus.minutes + " " + T.tr("min") : T.tr("Focus")
    words: note + ", " + title
    more: sample ? [] : [15, 25, 50].map(n => ({ text: n + " " + T.tr("min"), on: Focus.length === n, run: () => Focus.start(n) })).concat(runs ? [{ text: T.tr("End"), icon: "media-playback-stop-symbolic", run: () => Focus.stop() }] : [])
    function hit() { if (sample) return; if (runs) Ui.toggle("control", screen); else Focus.start(Focus.length) }

    component Go: CalRound { activeFocusOnTab: false; icon: me.runs ? "media-playback-stop-symbolic" : "media-playback-start-symbolic"; tip: me.runs ? T.tr("End") : T.tr("Start"); onHit: if (!me.sample) { if (me.runs) Focus.stop(); else Focus.start(Focus.length) } }
    Item {
        visible: me.size === "s"; anchors { fill: parent; margins: 16 }
        FocusDial { anchors.horizontalCenter: parent.horizontalCenter; width: 128; height: 128; thick: 9 }
        Text { anchors { left: parent.left; leftMargin: 2; bottom: lower.top } text: me.title; color: me.ink; font.pixelSize: 21; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
        Text { id: lower; anchors { left: parent.left; leftMargin: 2; right: go.left; rightMargin: 6; bottom: parent.bottom } text: me.note; color: me.dim; font.pixelSize: 12; elide: Text.ElideRight }
        Go { id: go; width: 38; height: 38; anchors { right: parent.right; bottom: parent.bottom } }
    }
    Item {
        visible: me.size === "m"; anchors { fill: parent; margins: 14 }
        FocusDial { id: dial; width: parent.height; height: width; thick: 6 }
        Column {
            anchors { left: dial.right; leftMargin: 16; right: go2.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            Text { text: me.title; color: me.ink; font.pixelSize: 28; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
            Text { width: parent.width; text: me.note; color: me.dim; font.pixelSize: 12; elide: Text.ElideRight }
        }
        Go { id: go2; width: 42; height: 42; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
    }
}
