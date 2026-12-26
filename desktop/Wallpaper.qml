import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    property rect ledge      // where the dock is, rain falls on it
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desktop"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.base
    id: win      // KWin takes it for the desktop by its namespace, so "show desktop" keeps it
    // the desktop takes the keyboard only when it is clicked, not by appearing
    property bool there: false
    onBackingWindowVisibleChanged: if (!backingWindowVisible) there = false
    Timer { interval: 800; running: win.backingWindowVisible; onTriggered: win.there = true }
    WlrLayershell.keyboardFocus: (icons.on || Widgets.any) && there ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    Image {
        id: pic
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; retainWhileLoading: true
        sourceSize: Qt.size(width, height); source: Picture.source
        onStatusChanged: if (status === Image.Error && source !== Picture.own) source = Picture.own
    }
    Sample { source: pic.status === Image.Ready && Theme.sheer ? pic.source : ""; aspect: win.width / win.height; onRead: m => Behind.keep(win.screen, m) }
    LiveWall { anchors.fill: parent; picture: pic; screen: win.screen }
    DeskIcons { id: icons; anchors.fill: parent; screen: win.screen }
    WidgetLayer { anchors.fill: parent; screen: win.screen; picture: pic; onLeave: icons.forceActiveFocus() }
    Weather { anchors.fill: parent; screen: win.screen; picture: pic.source; ledge: win.ledge }
}
