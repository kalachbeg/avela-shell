import QtQuick
import "I18n.js" as T

// Words of one's own, as large as there is room for. What is typed is kept a moment after the last letter; Escape gives the keys back.
Widget {
    id: me
    readonly property bool quote: look === "quote"
    readonly property string wish: look === "hand" ? "hand" : quote ? "serif" : "grotesk"
    readonly property string example: T.tr(quote ? "Slowly is also a way to get there" : look === "hand" ? "Drink some water" : "Make something today")
    readonly property string given: sample ? it.text || example : it.text ?? ""
    readonly property real most: ({ s: 44, m: 72, l: 118 })[size] * (look === "hand" ? 1.2 : 1)
    readonly property string family: face(wish)
    readonly property int heavy: look === "large" ? Math.max(700, weight(wish)) : weight(wish)
    readonly property real spacing: look === "large" ? -.6 : 0
    words: given.slice(0, 200) || T.tr("Write something")
    busy: edit.activeFocus
    more: [{ text: T.tr("Write") + " …", icon: "document-edit-symbolic", run: () => Qt.callLater(hit) }]
    function hit() { if (!sample) edit.forceActiveFocus() }
    function keep() { soon.stop(); if (!sample && edit.text !== (it.text ?? "")) change({ text: edit.text }) }
    Item {
        id: room; anchors { fill: parent; leftMargin: me.quote ? 44 : 18; rightMargin: 18; topMargin: 12; bottomMargin: 12 }
        Rectangle { visible: me.quote; x: -24; width: Math.max(3, me.most / 12); radius: width / 2; y: (room.height - height) / 2; height: Math.min(room.height, (edit.activeFocus ? edit.height : drawn.contentHeight) - 4); color: me.tint }
        // how large it can be is found out by a text that nobody sees
        component Words: Text { width: room.width; height: room.height; wrapMode: Text.Wrap; fontSizeMode: Text.Fit; minimumPixelSize: 9; textFormat: Text.PlainText; horizontalAlignment: me.quote ? Text.AlignLeft : Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font { family: me.family; weight: me.heavy; variableAxes: me.axes(me.wish, me.heavy); italic: me.quote; letterSpacing: me.spacing; pixelSize: me.most } }
        Words { id: fit; visible: false; text: edit.text || me.example }
        // lines closer together than a field to write in can have them
        Words { id: drawn; visible: !edit.activeFocus; text: edit.text || (me.sample ? "" : T.tr("Write something")); color: edit.text ? me.ink : me.dim; lineHeight: me.look === "hand" ? .72 : me.quote ? .84 : .88; renderType: Text.CurveRendering; Accessible.ignored: true }
        TextEdit {
            id: edit; opacity: activeFocus ? 1 : 0
            width: room.width; y: Math.max(0, (room.height - height) / 2); height: Math.min(implicitHeight, room.height); clip: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; horizontalAlignment: me.quote ? TextEdit.AlignLeft : TextEdit.AlignHCenter; renderType: TextEdit.CurveRendering
            color: me.ink; selectionColor: me.tint; selectedTextColor: Theme.textOn(me.tint); enabled: !me.sample; activeFocusOnTab: false; selectByMouse: activeFocus; readOnly: !activeFocus; Accessible.name: T.tr("Own words")
            font { family: me.family; weight: me.heavy; variableAxes: me.axes(me.wish, me.heavy); italic: me.quote; letterSpacing: me.spacing; pixelSize: fit.fontInfo.pixelSize }
            property string shown: me.given
            onShownChanged: if (text !== shown && !activeFocus) text = shown
            Component.onCompleted: text = shown
            onTextChanged: if (activeFocus) { if (length > 400) remove(400, length); soon.restart() }
            onActiveFocusChanged: if (!activeFocus) { me.keep(); deselect() }
            Keys.onEscapePressed: e => { me.keep(); e.accepted = false }
        }
    }
    Timer { id: soon; interval: 700; onTriggered: me.keep() }
    Component.onDestruction: keep()
}
