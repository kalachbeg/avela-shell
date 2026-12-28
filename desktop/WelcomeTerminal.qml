import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Who greets in a new terminal: the sign of Avela, one of the little figures, or nobody.
ColumnLayout {
    id: f
    property var win: null
    readonly property bool known: Pets.list.length > 0
    function note() { if (win && known && !win.friend) win.friend = [Pets.greeting, Pets.figure] }      // for "Everything as before"
    onKnownChanged: note()
    onWinChanged: note()
    spacing: 14
    SetChoice { Layout.fillWidth: true; model: [["pet", T.tr("A sign or a figure")], ["before", T.tr("Avela's sign")], ["none", T.tr("Nothing")]]; value: Pets.greeting; onPick: v => Pets.set("greeting", v) }
    WelcomeScroll {
        Layout.fillWidth: true; Layout.fillHeight: true; tall: all.implicitHeight
        opacity: Pets.greeting === "pet" ? 1 : .7; Behavior on opacity { Glide {} }
        Column {
            id: all; width: parent.width; spacing: 10
            PetGallery { width: parent.width; columns: 5; signs: true; most: 5; onPicked: if (Pets.greeting !== "pet") Pets.set("greeting", "pet") }
            PetGallery { width: parent.width; columns: 5; onPicked: if (Pets.greeting !== "pet") Pets.set("greeting", "pet") }
        }
    }
}
