import QtQuick
import "I18n.js" as T

// A note to write on. What is typed is kept a moment after the last letter; Escape gives the keys back.
Widget {
    id: me
    readonly property bool paper: look === "paper"
    readonly property color sheet: Theme.material.mix(Theme.solid, Theme.material.light(Theme.ink) > .5 ? Theme.ink : Theme.base, .42)
    readonly property color pen: paper ? Theme.textOn(sheet) : ink
    words: (sample ? "" : it.text ?? "").slice(0, 200) || T.tr("Write something")
    busy: edit.activeFocus
    function hit() { if (!sample) edit.forceActiveFocus() }
    function keep() { soon.stop(); if (!sample && edit.text !== (it.text ?? "")) change({ text: edit.text }) }
    // the frame draws the shadow of it, see WidgetFrame.qml
    Rectangle { visible: me.paper; anchors.fill: parent; radius: Theme.radius + 6; color: me.sheet; Grain { anchors.fill: parent; radius: parent.radius } }
    Text { visible: !edit.text && !edit.activeFocus; anchors { fill: view; } text: T.tr("Write something"); wrapMode: Text.Wrap; color: me.pen; opacity: .6; font.pixelSize: edit.font.pixelSize }
    Flickable {
        id: view; anchors { fill: parent; margins: 18; topMargin: 16; bottomMargin: 14 } clip: true; contentHeight: edit.height; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height
        function show(r) { if (r.y < contentY) contentY = r.y; else if (r.y + r.height > contentY + height) contentY = r.y + r.height - height }
        TextEdit {
            id: edit
            width: view.width; height: Math.max(implicitHeight, view.height); wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; color: me.pen; selectionColor: me.pen; selectedTextColor: me.sheet; font.pixelSize: me.size === "s" ? 14 : 15; selectByMouse: activeFocus; enabled: !me.sample; activeFocusOnTab: false
            readOnly: !activeFocus; Accessible.name: T.tr("Notes")
            property string given: me.sample ? T.tr("Milk, bread, avocados\n\nCall grandma on Sunday") : me.it.text ?? ""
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
