import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.kicker as Kicker
import "I18n.js" as T
PlasmoidItem {
    id: root
    switchWidth: 300; switchHeight: 300
    hideOnWindowDeactivate: true
    readonly property color ink: Kirigami.Theme.textColor
    readonly property color soft: Qt.alpha(ink, .7)
    readonly property color sky: Kirigami.Theme.focusColor
    property var allApps: null
    readonly property var pins: rootModel.favoritesModel
    readonly property var defaults: ["org.kde.dolphin.desktop", "firefox.desktop", "org.kde.konsole.desktop", "org.kde.discover.desktop", "avela-settings.desktop"]
    Kicker.RootModel {
        id: rootModel
        autoPopulate: false; appNameFormat: 0; flat: true; sorted: true; showSeparators: false; appletInterface: root
        showAllApps: true; showAllAppsCategorized: false; showTopLevelItems: false
        showRecentApps: false; showRecentDocs: false; showPowerSession: false; showFavoritesPlaceholder: false
        onRefreshed: root.findAll(); onCountChanged: root.findAll()
        Component.onCompleted: {
            favoritesModel.initForClient("avela.launcher.favorites")
            refresh(); seed.start()
        }
    }
    Timer { id: seed; interval: 1500; onTriggered: { if (root.pins.isFavorite("preferred://browser")) root.pins.removeFavorite("preferred://browser"); if (Plasmoid.configuration.seeded) return; root.defaults.forEach(a => { const id = "applications:" + a; if (!root.pins.isFavorite(id)) root.pins.addFavorite(id) }); Plasmoid.configuration.seeded = true } }
    function findAll() { for (let i = 0; i < rootModel.count; i++) { const m = rootModel.modelForRow(i); if (m && m.description === "KICKER_ALL_MODEL") { root.allApps = m; return } } }
    Kicker.RunnerModel { id: runner; appletInterface: root; mergeResults: true; favoritesModel: rootModel.favoritesModel }
    Kicker.SystemModel { id: sys; favoritesModel: rootModel.systemFavoritesModel }
    KCoreAddons.KUser { id: user }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 30; Layout.maximumWidth: 30
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded
        Item { x: Math.round((parent.width - width) / 2); y: Math.round((parent.height - height) / 2); width: 20; height: 20; opacity: parent.pressed ? .7 : 1
            Kirigami.Icon { anchors.fill: parent; source: "avela-start"; roundToIconSize: false } }
    }

    component Tile: Item {
        id: tile
        required property int index
        required property var model
        readonly property bool here: GridView.isCurrentItem && GridView.view.activeFocus
        width: GridView.view.cellWidth; height: GridView.view.cellHeight
        function run() { GridView.view.model.trigger(index, "", null); root.expanded = false }
        Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 14; color: root.ink; opacity: tile.here ? .16 : ma.containsMouse ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Kirigami.Icon { id: ic; anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 42; height: 42; roundToIconSize: false; source: tile.model.decoration; scale: ma.pressed ? .92 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
        Text { anchors { top: ic.bottom; topMargin: 7; left: parent.left; right: parent.right; margins: 2 } text: tile.model.display ?? ""; color: root.ink; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; maximumLineCount: 1 }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: e => { if (e.button === Qt.LeftButton) tile.run(); else { pin.fav = tile.model.favoriteId ?? ""; if (pin.fav) pin.popup() } } }
    }
    component Head: Text { color: root.soft; font.pixelSize: 12; font.weight: Font.DemiBold }

    fullRepresentation: FocusScope {
        id: full
        Rectangle { anchors.fill: parent; anchors.margins: -4; radius: 14; color: Qt.alpha(Kirigami.Theme.backgroundColor, .65) }
        Layout.minimumWidth: 600; Layout.maximumWidth: 600; Layout.preferredWidth: 600
        readonly property int h: Screen.height > 200 ? Math.min(640, Screen.height - 110) : 640
        Layout.minimumHeight: h; Layout.maximumHeight: h; Layout.preferredHeight: h
        readonly property var hits: runner.count > 0 ? runner.modelForRow(0) : null
        readonly property bool searching: field.text !== ""
        Connections { target: root; function onExpandedChanged() { field.text = ""; apps.positionViewAtBeginning(); if (root.expanded) field.forceActiveFocus() } }
        function type(e) { if (e.text && e.text >= " " && e.text !== "\x7f" && !(e.modifiers & Qt.ControlModifier)) { field.text += e.text; field.forceActiveFocus(); e.accepted = true } }

        Rectangle {
            id: bar; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 } height: 46; radius: 23
            color: Qt.alpha(root.ink, .12); border.width: 1; border.color: field.activeFocus ? Qt.alpha(Kirigami.Theme.focusColor, .5) : "transparent"
            Kirigami.Icon { x: 17; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: "search-symbolic"; color: root.soft; isMask: true }
            TextInput {
                id: field; anchors { left: parent.left; right: parent.right; leftMargin: 46; rightMargin: 20; verticalCenter: parent.verticalCenter }
                color: root.ink; font.pixelSize: 15; clip: true; selectByMouse: true; selectionColor: root.sky; focus: true
                onTextChanged: { runner.query = text; list.currentIndex = 0 }
                Text { visible: !field.text; text: T.tr("Search applications, files and settings"); color: root.soft; font: field.font }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) { if (text) text = ""; else root.expanded = false; e.accepted = true }
                    else if (e.key === Qt.Key_Down) { if (full.searching) list.incrementCurrentIndex(); else favs.forceActiveFocus(); e.accepted = true }
                    else if (e.key === Qt.Key_Up && full.searching) { list.decrementCurrentIndex(); e.accepted = true }
                    else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && full.searching && full.hits && list.count > 0) { full.hits.trigger(Math.max(0, list.currentIndex), "", null); root.expanded = false; e.accepted = true }
                }
            }
        }
        Item {
            id: home; anchors { left: parent.left; right: parent.right; top: bar.bottom; bottom: foot.top; leftMargin: 14; rightMargin: 14; topMargin: 16; bottomMargin: 6 }
            opacity: full.searching ? 0 : 1; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: 130 } }
            Head { id: h1; x: 8; text: T.tr("Pinned") }
            GridView {
                id: favs; anchors { left: parent.left; right: parent.right; top: h1.bottom; topMargin: 6 } height: Math.min(2, Math.max(1, Math.ceil(count / 6))) * cellHeight
                cellWidth: Math.floor(width / 6); cellHeight: 92; clip: true; interactive: count > 12; model: root.pins; delegate: Tile {}
                keyNavigationEnabled: true
                Keys.onReturnPressed: currentItem?.run(); Keys.onEnterPressed: currentItem?.run(); Keys.onEscapePressed: root.expanded = false
                Keys.onUpPressed: e => { if (currentIndex < 6) field.forceActiveFocus(); else moveCurrentIndexUp() }
                Keys.onDownPressed: e => { if (currentIndex + 6 >= count) apps.forceActiveFocus(); else moveCurrentIndexDown() }
                Keys.onPressed: e => full.type(e)
            }
            Head { id: h2; x: 8; anchors.top: favs.bottom; anchors.topMargin: 14; text: T.tr("All applications") }
            GridView {
                id: apps; anchors { left: parent.left; right: parent.right; top: h2.bottom; bottom: parent.bottom; topMargin: 6 }
                cellWidth: Math.floor(width / 6); cellHeight: 92; clip: true; model: root.allApps; delegate: Tile {}
                boundsBehavior: Flickable.StopAtBounds; keyNavigationEnabled: true
                QQC.ScrollBar.vertical: QQC.ScrollBar { policy: QQC.ScrollBar.AsNeeded }
                Keys.onReturnPressed: currentItem?.run(); Keys.onEnterPressed: currentItem?.run(); Keys.onEscapePressed: root.expanded = false
                Keys.onUpPressed: e => { if (currentIndex < 6) favs.forceActiveFocus(); else moveCurrentIndexUp() }
                Keys.onPressed: e => full.type(e)
            }
        }
        ListView {
            id: list; anchors.fill: home; visible: full.searching; model: full.searching ? full.hits : null; clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            delegate: Item {
                id: hit; required property int index; required property var model
                width: ListView.view.width; height: 54
                Rectangle { anchors.fill: parent; radius: 14; color: root.ink; opacity: hit.ListView.isCurrentItem ? .14 : hm.containsMouse ? .08 : 0 }
                Kirigami.Icon { id: hi; x: 12; anchors.verticalCenter: parent.verticalCenter; width: 34; height: 34; roundToIconSize: false; source: hit.model.decoration }
                Column { anchors { left: hi.right; right: parent.right; leftMargin: 14; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    Text { width: parent.width; text: hit.model.display ?? ""; color: root.ink; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; visible: text !== ""; text: hit.model.description ?? ""; color: root.soft; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                MouseArea { id: hm; anchors.fill: parent; hoverEnabled: true; onClicked: { full.hits.trigger(hit.index, "", null); root.expanded = false } }
            }
        }
        Text { anchors.centerIn: home; visible: full.searching && !runner.querying && list.count === 0; text: T.tr("No results"); color: root.soft; font.pixelSize: 14 }
        Item {
            id: foot; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 22; rightMargin: 14; bottomMargin: 10 } height: 44
            Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top; rightMargin: 8 } height: 1; color: Qt.alpha(root.ink, .12) }
            Text { y: 18; text: user.fullName || user.loginName; color: root.ink; font.pixelSize: 13; font.weight: Font.Medium }
            Row { anchors { right: parent.right; bottom: parent.bottom } spacing: 2
                Repeater { model: sys
                    Item { id: pw; required property int index; required property var model
                        readonly property bool want: ["lock-screen", "suspend", "logout", "reboot", "shutdown"].indexOf(model.favoriteId) >= 0
                        visible: want; width: want ? 36 : 0; height: 34
                        Rectangle { anchors.fill: parent; radius: 12; color: root.ink; opacity: pm.containsMouse ? .12 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
                        Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: ({ "lock-screen": "system-lock-screen-symbolic", "suspend": "system-suspend-symbolic", "logout": "system-log-out-symbolic", "reboot": "system-reboot-symbolic", "shutdown": "system-shutdown-symbolic" })[pw.model.favoriteId] ?? ""; color: pm.containsMouse ? root.ink : root.soft; isMask: true }
                        MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; onClicked: { root.expanded = false; sys.trigger(pw.index, "", null) } }
                        QQC.ToolTip { visible: pm.containsMouse; delay: 500; text: pw.model.display ?? "" }
                    } } }
        }
        QQC.Menu { id: pinMenu
            property string fav: ""
            QQC.MenuItem { readonly property bool on: pinMenu.fav !== "" && root.pins.isFavorite(pinMenu.fav); text: on ? T.tr("Unpin") : T.tr("Pin"); onTriggered: on ? root.pins.removeFavorite(pinMenu.fav) : root.pins.addFavorite(pinMenu.fav) } }
        Component.onCompleted: root.pinMenuRef = pinMenu
    }
    property var pinMenuRef: null
    QtObject { id: pin; property string fav: ""; function popup() { root.pinMenuRef.fav = ""; root.pinMenuRef.fav = fav; root.pinMenuRef.popup() } }
}
