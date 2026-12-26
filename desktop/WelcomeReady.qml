import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// What everybody needs on the first day; a click goes there.
ColumnLayout {
    id: f
    property var win: null
    readonly property string aside: win?.again && win.changed ? T.tr("Everything as before") : ""
    function turn() { win.undo() }
    spacing: 8
    component Tip: Rectangle {
        id: tip
        property string icon
        property string text
        property string sub
        signal hit()
        Layout.fillWidth: true; Layout.fillHeight: true; Layout.maximumHeight: 68; implicitHeight: 58; radius: 18; color: Qt.alpha(Theme.ink, over.containsMouse ? .09 : .05); border { width: activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : Theme.line }
        Behavior on color { Tint {} }
        activeFocusOnTab: true; Accessible.role: Accessible.Link; Accessible.name: text; Accessible.description: sub; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Icon { id: pic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 34; name: tip.icon }
        Column {
            anchors { left: pic.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 1
            Text { width: parent.width; text: tip.text; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Text { width: parent.width; text: tip.sub; color: Theme.dim; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tip.hit() }
    }
    Tip { icon: "avela-start"; text: T.tr("The Windows key opens the start menu"); sub: T.tr("All your programs are there, and in the dock at the bottom."); onHit: { f.win.leave(); Ui.toggle("launchpad", f.win.screen) } }
    Tip { icon: "edit-find"; text: T.tr("Just type to search"); sub: T.tr("In the start menu: programs, files and settings, by name."); onHit: { f.win.leave(); Ui.toggle("launchpad", f.win.screen) } }
    Tip { icon: "avela-settings"; text: T.tr("Settings for everything"); sub: T.tr("Screen, sound, Wi-Fi, colours. This assistant is there too, under Desktop."); onHit: f.win.leave(Prefs.folder + "/bin/avela", "settings", "look") }
    Tip { icon: "plasmadiscover"; text: T.tr("New programs come from the store"); sub: T.tr("It is called Discover. No searching the web, no setup files."); onHit: f.win.leave("plasma-discover") }
    Tip { icon: "help-browser"; text: T.tr("When something does not work"); sub: T.tr("Settings, What is wrong? finds the reason and helps to repair it."); onHit: f.win.leave(Prefs.folder + "/bin/avela", "settings", "doctor") }
    RowLayout {
        visible: say.text !== ""; Layout.topMargin: 6; spacing: 12
        Text { id: say; Layout.fillWidth: true; text: Get.s.why && Get.s.todo.length ? T.tr("Your programs are fetched as soon as there is a network.") : Get.word; color: Theme.ink; font.pixelSize: 13; elide: Text.ElideRight }
        Rectangle { visible: Get.running; implicitWidth: 130; implicitHeight: 6; radius: 3; color: Qt.alpha(Theme.ink, .12); Rectangle { width: Math.max(6, parent.width * Get.s.part); height: 6; radius: 3; color: Theme.fill; Behavior on width { Glide {} } } }
    }
    Item { Layout.fillHeight: true }
}
