import QtQuick
import org.kde.pipewire as Pw
import org.kde.taskmanager as Kde

// A live picture of a window, from KWin. In a file of its own: without KDE's PipeWire part the dock still works and shows icons.
Pw.PipeWireSourceItem {
    property alias window: ask.uuid
    nodeId: ask.nodeId; objectSerial: ask.objectSerial
    Kde.ScreencastingRequest { id: ask }
}
