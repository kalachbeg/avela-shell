import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Unfolds below the volume in the control panel: the programs one by one, and the device they are heard on.
Item {
    id: more
    property bool open: false
    property bool shown: false      // the panel is there
    property bool still: false      // for a moment already: from now on changes move
    property real most: 330      // room on the screen
    onShownChanged: { still = false; if (shown) settle.restart(); else settle.stop() }
    Timer { id: settle; interval: 400; onTriggered: more.still = true }
    readonly property real whole: Math.min(col.implicitHeight, Math.max(110, Math.min(330, most)))
    implicitHeight: open ? whole : 0; visible: implicitHeight > 0; clip: true
    readonly property real part: whole > 0 ? Math.min(1, implicitHeight / whole) : 0
    Behavior on implicitHeight { enabled: more.still; Glide {} }
    Flickable {
        id: view; width: parent.width; height: more.whole; contentHeight: col.implicitHeight; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height + 1; opacity: more.open ? 1 : 0; Behavior on opacity { Glide { duration: Theme.quick } }
        readonly property bool long: interactive
        ColumnLayout {
            id: col; width: view.width - (view.long ? 14 : 0); spacing: 8
            SoundList { id: programs; on: more.open && more.visible; Layout.fillWidth: true }
            Text { visible: programs.count === 0; Layout.fillWidth: true; Layout.topMargin: 4; Layout.bottomMargin: 4; horizontalAlignment: Text.AlignHCenter; text: T.tr("No program plays right now"); color: Theme.dim; font.pixelSize: 12 }
            Text { visible: outs.count > 1; Layout.topMargin: 2; text: T.tr("Heard on"); color: Theme.dim; font.pixelSize: 11 }
            ColumnLayout {
                visible: outs.count > 1; Layout.fillWidth: true; spacing: 4
                Repeater { id: outs; model: ScriptModel { values: more.open ? Sound.devices.filter(d => d.isSink) : [] }
                    SetRow { required property var modelData; readonly property var what: Sound.about(modelData); Layout.preferredHeight: 38; icon: what[2]; text: what[0]; note: what[1]; on: modelData === Sound.chosenOut; onHit: Sound.choose(modelData) } }
            }
        }
    }
    SetScroll { view: view }
    // the keyboard may walk to a row out of sight
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        let p = focused; while (p && p !== col) p = p.parent
        if (!p) return
        const y = focused.mapToItem(col, 0, 0).y
        if (y < view.contentY) view.contentY = Math.max(0, y - 4); else if (y + focused.height > view.contentY + view.height) view.contentY = y + focused.height - view.height + 4
    }
}
