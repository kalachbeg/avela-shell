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

    component Go: WidgetKey { of: me; full: true; icon: me.runs ? "media-playback-stop-symbolic" : "media-playback-start-symbolic"; tip: me.runs ? T.tr("End") : T.tr("Start"); onHit: if (!me.sample) { if (me.runs) Focus.stop(); else Focus.start(Focus.length) } }
    Item {
        visible: me.look === "dial" && me.size === "s"; anchors { fill: parent; margins: 16 }
        FocusDial { anchors.horizontalCenter: parent.horizontalCenter; width: 128; height: 128; thick: 9 }
        Text { anchors { left: parent.left; leftMargin: 2; bottom: lower.top } text: me.title; color: me.ink; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 21; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
        Text { id: lower; anchors { left: parent.left; leftMargin: 2; right: go.left; rightMargin: 6; bottom: parent.bottom } text: me.note; color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: 12; elide: Text.ElideRight }
        Go { id: go; width: 38; height: 38; anchors { right: parent.right; bottom: parent.bottom } }
    }
    Item {
        visible: me.look === "dial" && me.size === "m"; anchors { fill: parent; margins: 14 }
        FocusDial { id: dial; width: parent.height; height: width; thick: 6 }
        Column {
            anchors { left: dial.right; leftMargin: 16; right: go2.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            Text { text: me.title; color: me.ink; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 28; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
            Text { width: parent.width; text: me.note; color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: 12; elide: Text.ElideRight }
        }
        Go { id: go2; width: 42; height: 42; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
    }

    // ---- the minutes that are left, large, over a line that fills
    Item {
        visible: me.look === "time"; anchors { fill: parent; margins: 20; topMargin: 18 }
        Text { width: parent.width; text: me.note; color: me.dim; elide: Text.ElideRight; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } }
        Row {
            y: 36; spacing: 8
            Figure { id: left; text: me.runs ? Focus.clock : Focus.length; steady: true; size: me.runs ? me.size === "s" ? 44 : 62 : me.size === "s" ? 66 : 76; spacing: -.02; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
            Text { visible: !me.runs; anchors.bottom: left.bottom; anchors.bottomMargin: -5; text: T.tr("min"); color: me.dim; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 21; weight: Font.DemiBold } }
        }
        Go { id: start; width: 46; anchors { right: parent.right; bottom: parent.bottom } }
        Rectangle {
            anchors { left: parent.left; right: start.left; rightMargin: 16; verticalCenter: start.verticalCenter } height: 8; radius: 4; color: Qt.alpha(me.ink, .13)
            Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * (me.sample ? .4 : me.runs ? Focus.done : 0)); visible: me.sample || me.runs; color: me.tint }
        }
    }
}
