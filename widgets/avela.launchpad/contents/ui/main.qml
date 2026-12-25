import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker
import "I18n.js" as T
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    toolTipMainText: T.tr("Applications"); toolTipSubText: ""
    readonly property int cols: 7
    readonly property int rows: 5
    property var pagesModel: null
    Plasmoid.onActivated: win.toggle()
    Kicker.RootModel {
        id: rootModel
        autoPopulate: false; appNameFormat: 0; flat: true; sorted: true; showSeparators: false; appletInterface: root
        paginate: true; pageSize: root.cols * root.rows
        showAllApps: true; showAllAppsCategorized: false; showTopLevelItems: false
        showRecentApps: false; showRecentDocs: false; showPowerSession: false; showFavoritesPlaceholder: false
        onRefreshed: root.find(); onCountChanged: root.find()
        Component.onCompleted: { favoritesModel.initForClient("avela.launcher.favorites"); refresh() }
    }
    function find() { for (let i = 0; i < rootModel.count; i++) { const m = rootModel.modelForRow(i); if (m && m.description === "KICKER_ALL_MODEL") { root.pagesModel = m; return } } }
    Kicker.RunnerModel { id: runner; appletInterface: root; mergeResults: true; favoritesModel: rootModel.favoritesModel }

    fullRepresentation: MouseArea {
        id: btn
        Layout.minimumWidth: 60; Layout.maximumWidth: 60
        hoverEnabled: true
        onClicked: win.toggle()
        Item { x: Math.round((parent.width - width) / 2); y: Math.round((parent.height - height) / 2); width: 32; height: 32; opacity: btn.pressed ? .7 : 1
            Kirigami.Icon { anchors.fill: parent; source: "avela-start"; roundToIconSize: false } }
    }

    component App: Item {
        id: app
        required property int index
        required property var model
        property var source
        property bool current: false
        readonly property int ic: Math.max(32, Math.min(72, height - 36))      // small screens
        function run() { source.trigger(index, "", null); win.close() }
        Rectangle { anchors.centerIn: parent; width: Math.min(parent.width - 12, 150); height: Math.min(parent.height - 6, 138); radius: 22; color: "#f3ece4"; opacity: app.current ? .18 : ma.containsMouse ? .10 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Column {
            anchors.centerIn: parent; spacing: app.ic < 72 ? 6 : 10; width: Math.min(parent.width - 24, 138)
            Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: app.ic; height: app.ic; source: app.model.decoration; scale: ma.pressed ? .92 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
            Text { width: parent.width; text: app.model.display ?? ""; textFormat: Text.PlainText; color: "#f7f1ea"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; maximumLineCount: 1 }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: app.run() }
    }

    Kicker.DashboardWindow {
        id: win
        backgroundColor: "#99191817"
        visualParent: root
        keyEventProxy: field
        onKeyEscapePressed: { if (field.text) field.text = ""; else close() }
        onVisibleChanged: { field.text = ""; pages.positionViewAtBeginning(); pages.currentIndex = 0; if (visible) field.forceActiveFocus() }
        mainItem: MouseArea {
            id: page
            anchors.fill: parent
            onClicked: win.close()
            property int wheelSum: 0
            onWheel: e => { if (field.text) return; wheelSum += e.angleDelta.y || e.angleDelta.x; if (Math.abs(wheelSum) >= 120) { wheelSum > 0 ? pages.decrementCurrentIndex() : pages.incrementCurrentIndex(); wheelSum = 0 } }
            readonly property bool searching: field.text !== ""
            readonly property var hits: runner.count > 0 ? runner.modelForRow(0) : null
            Rectangle {
                id: box; anchors.horizontalCenter: parent.horizontalCenter; y: 64; width: 340; height: 42; radius: 21
                color: "#24f3ece4"; border.width: 1; border.color: Qt.alpha(Kirigami.Theme.focusColor, .4)
                Kirigami.Icon { x: 15; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: "search-symbolic"; isMask: true; color: Kirigami.Theme.focusColor }
                TextInput {
                    id: field; anchors { left: parent.left; right: parent.right; leftMargin: 43; rightMargin: 18; verticalCenter: parent.verticalCenter }
                    color: "#f7f1ea"; font.pixelSize: 15; clip: true; focus: true; selectionColor: Qt.darker(Kirigami.Theme.focusColor, 1.25)
                    onTextChanged: { runner.query = text; found.currentIndex = 0 }
                    Text { visible: !field.text; text: T.tr("Search"); color: "#b9a792"; font: field.font }
                    Keys.onPressed: e => {
                        const s = page.searching; let ok = true
                        if (e.key === Qt.Key_Escape) { if (text) text = ""; else win.close() }
                        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (s && found.currentItem) found.currentItem.run() }
                        else if (e.key === Qt.Key_Right) s ? found.moveCurrentIndexRight() : pages.incrementCurrentIndex()
                        else if (e.key === Qt.Key_Left) s ? found.moveCurrentIndexLeft() : pages.decrementCurrentIndex()
                        else if (e.key === Qt.Key_Down && s) found.moveCurrentIndexDown()
                        else if (e.key === Qt.Key_Up && s) found.moveCurrentIndexUp()
                        else ok = false
                        e.accepted = ok
                    }
                }
            }
            Item {
                id: area; anchors { top: box.bottom; bottom: dots.top; topMargin: 36; bottomMargin: 18; horizontalCenter: parent.horizontalCenter } width: Math.min(parent.width * .84, 1500)
                ListView {
                    id: pages; anchors.fill: parent; visible: !page.searching; orientation: ListView.Horizontal; snapMode: ListView.SnapOneItem; clip: true
                    highlightRangeMode: ListView.StrictlyEnforceRange; highlightMoveDuration: 260; boundsBehavior: Flickable.DragOverBounds
                    model: root.pagesModel ? Math.max(0, root.pagesModel.count - 1) : 0
                    delegate: Grid {
                        id: sheet; required property int index
                        readonly property var apps: root.pagesModel.modelForRow(index + 1)
                        width: pages.width; height: pages.height; columns: root.cols
                        Repeater { model: sheet.apps; App { width: sheet.width / root.cols; height: sheet.height / root.rows; source: sheet.apps } }
                    }
                }
                GridView {
                    id: found; anchors.fill: parent; visible: page.searching; clip: true; model: page.searching ? page.hits : null
                    cellWidth: Math.floor(width / root.cols); cellHeight: Math.floor(height / root.rows)
                    delegate: App { width: found.cellWidth; height: found.cellHeight; source: page.hits; current: GridView.isCurrentItem }
                }
            }
            Row {
                id: dots; anchors { bottom: parent.bottom; bottomMargin: 96; horizontalCenter: parent.horizontalCenter } spacing: 12; opacity: page.searching || pages.count < 2 ? 0 : 1
                Repeater { model: pages.count
                    Rectangle { required property int index; width: 9; height: 9; radius: 5; color: index === pages.currentIndex ? Kirigami.Theme.focusColor : "#55f3ece4"
                        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: pages.currentIndex = parent.index } } }
            }
        }
    }
}
