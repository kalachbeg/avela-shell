import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Programs most people miss on the first day. They are fetched for this user alone, so nobody is asked for a password.
ColumnLayout {
    id: f
    readonly property int n: Get.wanted.length
    readonly property string action: n === 0 ? "" : n === 1 ? T.tr("Fetch it and go on") : T.tr("Fetch %1 and go on").replace("%1", n)
    function act() { Get.start() }
    Component.onCompleted: Get.look()
    spacing: 8
    component Pick: Rectangle {
        id: one
        required property var modelData      // see Get.groups
        readonly property string app: modelData[0]
        readonly property bool there: Get.there.includes(app) || Get.s.done.includes(app)
        readonly property bool coming: Get.s.todo.includes(app)
        readonly property bool on: Get.wanted.includes(app)
        readonly property bool usable: !there && !coming && !Get.why
        readonly property string pic: [app, modelData[1].toLowerCase()].find(i => i !== "zoom" && Quickshell.iconPath(i, true) !== "") ?? ""      // "zoom" is a magnifier everywhere
        Layout.fillWidth: true; Layout.preferredWidth: 100; implicitHeight: 54; radius: 16
        color: on ? Qt.alpha(Theme.accent, .15) : Qt.alpha(Theme.ink, over.containsMouse && usable ? .09 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
        Behavior on color { Tint {} }
        activeFocusOnTab: usable; Accessible.role: Accessible.CheckBox; Accessible.name: modelData[1]; Accessible.description: say.text; Accessible.checkable: usable; Accessible.checked: on || there; Accessible.focusable: usable; Accessible.onPressAction: hit(); Accessible.onToggleAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        function hit() { if (usable) Get.tick(app) }
        Item {
            id: face; x: 11; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; opacity: one.usable || one.there ? 1 : .5
            Icon { visible: one.pic !== ""; anchors.fill: parent; implicitSize: 30; name: one.pic }
            Rectangle { visible: one.pic === ""; anchors.fill: parent; radius: 9; color: Qt.alpha(Theme.accent, .22); Text { anchors.centerIn: parent; text: one.modelData[1][0]; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold } }
        }
        Column {
            anchors { left: face.right; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; text: one.modelData[1]; color: one.usable ? Theme.ink : Theme.dim; font.pixelSize: 13; font.weight: one.on ? Font.DemiBold : Font.Normal; elide: Text.ElideRight }
            Text { id: say; visible: text !== ""; width: parent.width; text: one.there ? T.tr("Is there") : one.coming ? T.tr("Is coming") : one.modelData[2]; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
        }
        Rectangle { visible: one.on; anchors { right: parent.right; top: parent.top; margins: -4 } width: 20; height: 20; radius: 10; color: Theme.solid; Icon { anchors.centerIn: parent; implicitSize: 12; name: "checkmark-symbolic"; dark: true } }
        MouseArea { id: over; anchors.fill: parent; enabled: one.usable; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.hit() }
    }
    Flow {      // one press for several
        Layout.fillWidth: true; spacing: 8
        Repeater { model: Get.sets; SetPill { required property var modelData; choice: false; usable: !Get.why && Get.open(modelData).length > 0; text: modelData[0]; on: Get.whole(modelData); onHit: Get.take(modelData) } }
    }
    Item { Layout.fillWidth: true; Layout.fillHeight: true; Layout.topMargin: 4
    Flickable {
        id: list; anchors.fill: parent; contentHeight: rows.implicitHeight + 8; clip: true; boundsBehavior: Flickable.StopAtBounds
        function show(i) { const y = i.mapToItem(rows, 0, 0).y; if (y < contentY + 30) contentY = Math.max(0, y - 30); else if (y + i.height > contentY + height - 8) contentY = Math.min(contentHeight - height, y + i.height - height + 16) }
        Behavior on contentY { enabled: !list.moving; Glide {} }
        ColumnLayout {
            id: rows; width: list.width - 12; y: 4; spacing: 8
            Repeater {
                model: Get.groups
                ColumnLayout {
                    id: row
                    required property var modelData
                    Layout.fillWidth: true; spacing: 8
                    Text { Layout.topMargin: 6; text: row.modelData[0]; color: Theme.dim; font.pixelSize: 13; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
                    GridLayout { Layout.fillWidth: true; columns: 3; columnSpacing: 8; rowSpacing: 8; uniformCellWidths: true; Repeater { model: row.modelData.slice(1); Pick { onActiveFocusChanged: if (activeFocus) list.show(this) } } }
                }
            }
        }
    }
    SetScroll { view: list }
    }
    Text {
        Layout.fillWidth: true; Layout.topMargin: 4; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 12; lineHeight: 1.15; Accessible.role: Accessible.StaticText; Accessible.name: text
        text: Get.why === "trial" ? T.tr("Avela is only being tried out in a window here, so nothing is installed.") : Get.why === "flatpak" ? T.tr("The part that fetches programs, Flatpak, is not on this computer yet.")
            : f.n ? T.tr("About %1 to fetch.").replace("%1", Qt.locale().formattedDataSize(Get.size * 1e6, Get.size < 1000 ? 0 : 1, Locale.DataSizeSIFormat)) + " " + T.tr("No password is needed.") : T.tr("None is fine too: there are thousands more in the store.")
    }
    Loader { active: Get.why === "flatpak"; visible: active; Layout.fillWidth: true; sourceComponent: SetGet { packages: "flatpak"; onHere: Get.look() } }
}
