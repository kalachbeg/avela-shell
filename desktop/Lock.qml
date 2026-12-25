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
    Process { running: true; command: ["sh", "-c", "[ -e \"$0\" ] || hyprctl -j locked | grep -q true", root.mark]; onExited: code => { if (code === 0) Ui.locked = true } }
    // a film or a call holds all of this back
    component Away: IdleMonitor { property int minutes; enabled: minutes > 0 && !Prefs.inWindow; timeout: Math.max(1, minutes) * 60; respectInhibitors: true }
    Away { minutes: Prefs.lockAfter; onIsIdleChanged: if (isIdle) Ui.lock() }
    Away { minutes: Prefs.darkAfter; onIsIdleChanged: Windows.light(!isIdle) }
    Away { minutes: Prefs.sleepAfter; onIsIdleChanged: if (isIdle) Quickshell.execDetached(["systemctl", "suspend"]) }

    function attempt() { if (busy || typed === "") return; busy = true; wrong = false; if (!pam.start()) { busy = false; wrong = true } }
    PamContext {
        id: pam
        config: "system-auth"      // the same check as when you log in
        onPamMessage: if (responseRequired) respond(root.typed)      // comes at every try, also when nothing changed since the last
        onCompleted: result => { root.busy = false; root.typed = ""; if (result === PamResult.Success) Ui.locked = false; else { root.wrong = true; root.refused() } }
        onError: { root.busy = false; root.typed = ""; root.wrong = true; root.refused() }
    }

    // before sleep the lock comes first: logind waits until we let go. Also answers "loginctl lock-session".
    readonly property string session: { const s = Quickshell.env("XDG_SESSION_ID") ?? ""; return /^\d/.test(s) ? "_3" + s : s }
    Process {
        id: sleep
        running: !Prefs.inWindow
        command: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Avela", "--why=Locks the screen first", "gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1"]
        stdout: SplitParser { onRead: line => {
            if (line.includes("login1.Manager.PrepareForSleep (true")) { Ui.lock(); root.letGo() }
            else if (line.includes("/session/" + root.session + ":") && line.includes("login1.Session.Lock ")) Ui.lock()
        } }
        onExited: again.start()
    }
    property bool leaving: false
    function letGo() { leaving = true; if (lock.secure) { leaving = false; sleep.running = false } }      // the picture is covered now
    Timer { id: again; interval: 8000; onTriggered: sleep.running = !Prefs.inWindow }

    WlSessionLock {
        id: lock
        onSecureChanged: if (secure && root.leaving) root.letGo()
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
