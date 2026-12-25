import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

// The lock screen. The window manager keeps everything covered, even if this program stops; it then locks again on start.
Scope {
    id: root
    property bool wrong: false
    property bool busy: false
    property string typed: ""
    signal refused()
    readonly property string mark: Quickshell.env("XDG_RUNTIME_DIR") + "/avela-locked"
    Connections { target: Ui; function onLockedChanged() { root.typed = ""; root.wrong = false; Quickshell.execDetached(Ui.locked ? ["touch", root.mark] : ["rm", "-f", root.mark]) } }
    Process { running: true; command: ["test", "-e", root.mark]; onExited: code => { if (code === 0) Ui.locked = true } }
    IdleMonitor { enabled: !Prefs.inWindow; timeout: 600; respectInhibitors: true; onIsIdleChanged: if (isIdle) Ui.lock() }

    function attempt() { if (busy || typed === "") return; busy = true; wrong = false; if (!pam.start()) { busy = false; wrong = true } }
    PamContext {
        id: pam
        config: "system-auth"      // the same check as when you log in
        onPamMessage: if (responseRequired) respond(root.typed)      // comes at every try, also when nothing changed since the last
        onCompleted: result => { root.busy = false; root.typed = ""; if (result === PamResult.Success) Ui.locked = false; else { root.wrong = true; root.refused() } }
        onError: { root.busy = false; root.typed = ""; root.wrong = true; root.refused() }
    }

    WlSessionLock {
        locked: Ui.locked
        WlSessionLockSurface {
            color: "#1b1a19"
            LockFace {
                id: face; anchors.fill: parent
                picture: Picture.source; user: Quickshell.env("USER"); avatar: Login.avatar; fullName: Login.fullName
                busy: root.busy; wrong: root.wrong
                onSubmit: password => { root.typed = password; root.attempt() }
                onEdited: root.wrong = false
                Connections { target: root; function onRefused() { face.clear(); face.focusInput() } }
            }
        }
    }
}
