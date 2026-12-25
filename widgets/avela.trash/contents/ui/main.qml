import QtQuick
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5
import "I18n.js" as T
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    toolTipMainText: T.tr("Trash"); toolTipSubText: count > 0 ? count + " " + T.tr("items") : T.tr("Empty")
    readonly property string bin: StandardPaths.writableLocation(StandardPaths.GenericDataLocation).toString() + "/Trash/files"
    property bool ready: false      // without the folder the model would list another one
    readonly property int count: ready ? files.count : 0
    FolderListModel { id: files; showDirs: true; showHidden: true; showDotAndDotDot: false }
    P5.DataSource { id: sh; engine: "executable"; onNewData: s => { disconnectSource(s); if (s.startsWith("umask")) { files.folder = root.bin; root.ready = true } }
        Component.onCompleted: connectSource("umask 077; mkdir -p " + root.q(decodeURIComponent(root.bin.replace("file://", "")))) }
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    fullRepresentation: MouseArea {
        id: m
        Layout.minimumWidth: 52; Layout.maximumWidth: 52
        hoverEnabled: true
        onClicked: sh.connectSource("systemd-run --user --collect --quiet dolphin --new-window trash:/")
        Kirigami.Icon { x: Math.round((parent.width - 30) / 2); y: Math.round((parent.height - 30) / 2); width: 30; height: 30; roundToIconSize: false; source: root.count > 0 ? "avela-trash-full" : "avela-trash"; opacity: m.pressed ? .7 : 1; scale: drop.containsDrag ? 1.15 : 1 }
        DropArea { id: drop; anchors.fill: parent; keys: ["text/uri-list"]
            onDropped: d => { const u = d.urls.map(x => x.toString()).filter(x => x.startsWith("file://")); if (!u.length) return; for (let i = 0; i < u.length; i += 100) sh.connectSource("kioclient move " + u.slice(i, i + 100).map(root.q).join(" ") + " trash:/"); d.accept(Qt.MoveAction) } }
    }
}
