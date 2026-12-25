import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import "I18n.js" as T

// The lock screen. The window manager keeps everything covered, even if this program stops; it then locks again on start.
Scope {
    id: root
    property bool wrong: false
    property bool busy: false
    property string typed: ""
    readonly property string mark: Quickshell.env("XDG_RUNTIME_DIR") + "/avela-locked"
    Connections { target: Ui; function onLockedChanged() { root.typed = ""; root.wrong = false; Quickshell.execDetached(Ui.locked ? ["touch", root.mark] : ["rm", "-f", root.mark]) } }
    Process { running: true; command: ["test", "-e", root.mark]; onExited: code => { if (code === 0) Ui.locked = true } }
    IdleMonitor { enabled: !Prefs.inWindow; timeout: 600; respectInhibitors: true; onIsIdleChanged: if (isIdle) Ui.lock() }

    function attempt() { if (busy || typed === "") return; busy = true; wrong = false; if (!pam.start()) { busy = false; wrong = true } }
    PamContext {
        id: pam
        configDirectory: Qt.resolvedUrl("pam").toString().replace("file://", ""); config: "avela"
        onResponseRequiredChanged: if (responseRequired) respond(root.typed)
        onCompleted: result => { root.busy = false; root.typed = ""; if (result === PamResult.Success) Ui.locked = false; else root.wrong = true }
        onError: { root.busy = false; root.typed = ""; root.wrong = true }
    }

    WlSessionLock {
        locked: Ui.locked
        WlSessionLockSurface {
            id: face
            color: "#1b1a19"
            Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(width, height); source: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/avela-dark.png" }
            Rectangle { anchors.fill: parent; color: "#66191817" }
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Column {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * .2 } spacing: 4
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: 84; font.weight: Font.DemiBold }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, "dddd d. MMMM"); color: Theme.ink; font.pixelSize: 18 }
            }
            Surface {
                anchors.centerIn: parent; anchors.verticalCenterOffset: 70; width: 340; height: 124
                Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 18 } text: Quickshell.env("USER"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18 } height: 46; radius: 23; color: Qt.alpha(Theme.ink, .12); border { width: 1; color: root.wrong ? "#ff8a7a" : Qt.alpha(Theme.accent, .5) }
                    TextInput {
                        id: field; anchors { fill: parent; leftMargin: 20; rightMargin: 20 } verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password; color: Theme.ink; font.pixelSize: 15; focus: true; clip: true; readOnly: root.busy; opacity: root.busy ? .5 : 1
                        inputMethodHints: Qt.ImhSensitiveData; Accessible.name: T.tr("Password")
                        Component.onCompleted: forceActiveFocus()
                        onTextEdited: { root.typed = text; root.wrong = false }
                        onAccepted: root.attempt()
                        Keys.onEscapePressed: { text = ""; root.typed = "" }
                        Connections { target: root; function onTypedChanged() { if (field.text !== root.typed) field.text = root.typed } }
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: !field.text; text: root.wrong ? T.tr("Wrong password") : T.tr("Password"); color: root.wrong ? "#ff8a7a" : Theme.soft; font.pixelSize: 15 }
                    }
                }
            }
        }
    }
}
