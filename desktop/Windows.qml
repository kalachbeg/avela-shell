pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import org.kde.taskmanager as TM

// The only file that talks to the window manager. Another one can be supported by replacing it.
Singleton {
    id: root
    readonly property var desktops: vd.desktopIds
    readonly property var desktop: vd.currentDesktop
    readonly property var model: tasks
    property string activeName: ""

    function goTo(i) { Quickshell.execDetached(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "setCurrentDesktop", "i", String(i + 1)]) }
    function step(d) { const i = desktops.indexOf(desktop) + d; if (i >= 0 && i < desktops.length) goTo(i) }
    // a click: show the window, or put it away when it is already in front
    function click(row, active) { const i = tasks.makeModelIndex(row); if (active) tasks.requestToggleMinimized(i); else tasks.requestActivate(i) }
    function close(row) { tasks.requestClose(tasks.makeModelIndex(row)) }
    function read() { const i = tasks.activeTask; activeName = i && i.valid ? tasks.data(i, TM.AbstractTasksModel.AppName) || "" : "" }

    TM.VirtualDesktopInfo { id: vd }
    TM.TasksModel {
        id: tasks
        groupMode: TM.TasksModel.GroupDisabled
        onActiveTaskChanged: root.read(); onDataChanged: root.read(); onCountChanged: root.read()
    }
}
