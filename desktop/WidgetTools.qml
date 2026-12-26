import QtQuick
import "I18n.js" as T

// The bar at the top of the desktop while widgets are arranged: what to do, one more, one step back, and the end.
Item {
    id: me
    required property Item board
    FocusScope {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter; y: 58; width: row.width + 24; height: 56
        opacity: 0; Component.onCompleted: opacity = 1; Behavior on opacity { Glide {} }
        Keys.onEscapePressed: Widgets.done()
        Accessible.role: Accessible.ToolBar; Accessible.name: T.tr("Edit widgets")
        Glass { anchors.fill: parent; backdrop: me.board.picture; follow: Qt.point(box.x, box.y); radius: 28; tint: Qt.alpha(Theme.base, .93) }
        MouseArea { anchors.fill: parent }
        Row {
            id: row; x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Text { anchors.verticalCenter: parent.verticalCenter; leftPadding: 10; rightPadding: 14; text: Widgets.list.length ? T.tr("Drag to move, pull the corner for the size, click for more") : T.tr("None yet"); color: Theme.dim; font.pixelSize: 13 }
            SetPill { text: T.tr("Add widget"); onHit: Ui.toggle("widgets", me.board.screen) }
            SetPill { text: T.tr("Undo"); usable: Widgets.steps.length > 0; onHit: Widgets.undo() }
            SetPill { text: T.tr("Done"); on: true; onHit: Widgets.done() }
        }
    }
}
