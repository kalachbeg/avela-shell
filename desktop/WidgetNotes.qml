import QtQuick
import "I18n.js" as T

// A note to write on. What is typed is kept a moment after the last letter; Escape gives the keys back.
Widget {
    id: me
    readonly property bool quote: look === "quote"
    readonly property color pen: ink
    readonly property string wish: look === "hand" ? "hand" : quote ? "serif" : "plain"
    // handwriting is small for its size, large letters grow with the room and shrink with the text
    readonly property int px: { const large = quote ? Math.max(17, (size === "l" ? 46 : 32) - Math.max(0, edit.text.length - 40) / (size === "l" ? 7 : 5)) : size === "s" ? 14 : 15; return Math.round(large * ((it.face ?? wish) === "hand" ? 1.45 : 1)) }
    words: (sample ? "" : it.text ?? "").slice(0, 200) || T.tr("Write something")
    busy: edit.activeFocus
    function hit() { if (!sample) edit.forceActiveFocus() }
    function keep() { soon.stop(); if (!sample && edit.text !== (it.text ?? "")) change({ text: edit.text }) }
    Text { visible: !edit.text && !edit.activeFocus; anchors { fill: view; } text: T.tr("Write something"); wrapMode: Text.Wrap; color: me.dim; font: edit.font }
    Flickable {
        id: view; anchors { fill: parent; margins: me.quote ? 26 : 20; topMargin: me.quote ? 22 : 17; bottomMargin: 15 } clip: true; contentHeight: edit.height; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height
        function show(r) { if (r.y < contentY) contentY = r.y; else if (r.y + r.height > contentY + height) contentY = r.y + r.height - height }
        TextEdit {
            id: edit
            width: view.width; height: Math.max(implicitHeight, view.height); wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; color: me.pen; selectionColor: me.pen; selectedTextColor: me.back; font { family: me.face(me.wish); variableAxes: me.axes(me.wish, me.wish === "plain" && !me.it.face ? Font.Normal : me.weight(me.wish)); weight: me.wish === "plain" && !me.it.face ? Font.Normal : me.weight(me.wish); pixelSize: me.px } selectByMouse: activeFocus; enabled: !me.sample; activeFocusOnTab: false
            readOnly: !activeFocus; Accessible.name: T.tr("Notes")
            property string given: me.sample ? me.quote ? T.tr("Call grandma on Sunday") : T.tr("Milk, bread, avocados\n\nCall grandma on Sunday") : me.it.text ?? ""
            onGivenChanged: if (text !== given && !activeFocus) text = given
            Component.onCompleted: text = given
            onTextChanged: if (activeFocus) soon.restart()
            onCursorRectangleChanged: if (activeFocus) view.show(cursorRectangle)
            onActiveFocusChanged: if (!activeFocus) { me.keep(); deselect() }
            Keys.onEscapePressed: e => { me.keep(); e.accepted = false }
        }
    }
    Timer { id: soon; interval: 700; onTriggered: me.keep() }
    Component.onDestruction: keep()
}
