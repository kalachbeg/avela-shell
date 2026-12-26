import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager
import "I18n.js" as T
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property string app: ""
    TaskManager.VirtualDesktopInfo { id: vd }
    TaskManager.ActivityInfo { id: ai }
    TaskManager.TasksModel { id: tm; virtualDesktop: vd.currentDesktop; activity: ai.currentActivity; filterByVirtualDesktop: true; filterByActivity: true; groupMode: TaskManager.TasksModel.GroupDisabled
        onActiveTaskChanged: root.read(); onDataChanged: root.read(); onCountChanged: root.read() }
    function read() { const i = tm.activeTask; root.app = i && i.valid ? (tm.data(i, TaskManager.AbstractTasksModel.AppName) || "") : "" }
    fullRepresentation: Item {
        Layout.minimumWidth: lbl.width + 16; Layout.maximumWidth: Layout.minimumWidth; Layout.preferredWidth: Layout.minimumWidth
        Text { id: lbl; anchors.verticalCenter: parent.verticalCenter; x: 8; width: Math.min(implicitWidth, 260); elide: Text.ElideRight; textFormat: Text.PlainText
            text: root.app || T.tr("Desktop"); color: Kirigami.Theme.textColor; font.pixelSize: 13; font.weight: Font.DemiBold }
    }
}
