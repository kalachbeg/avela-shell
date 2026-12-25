//@ pragma UseQApplication
//@ pragma IconTheme breeze-dark
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import Quickshell.Wayland

// The login screen: the face of the lock screen, with greetd behind it. greetd checks the password and starts the session.
ShellRoot {
    settings.watchFiles: false      // an update must not reload the running shell, least of all while locked
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string look: Quickshell.env("AVELA_LOGIN") || "/var/lib/avela-login/look"      // written by "avela-color login"
    property bool wrong: false
    property bool busy: false
    property string message: ""
    property string secret: ""
    property var sessions: []      // [{ name, exec, desktop }]
    signal emptied()

    FileView { path: root.look + "/who.json"; blockLoading: true; printErrors: false; JsonAdapter { id: who; property string user: ""; property string fullName: ""; property string avatar: ""; property string picture: ""; property string session: "" } }
    FileView { id: memory; path: root.home + "/last.json"; blockLoading: true; printErrors: false; JsonAdapter { id: last; property string session: "" } }
    Process {
        running: true
        command: ["sh", "-c", "for f in /usr/share/wayland-sessions/*.desktop; do [ -e \"$f\" ] || continue; g() { sed -n '/^\\[Desktop Entry\\]/,/^\\[Desktop [^E]/p' \"$f\" | sed -n \"s/^$1=//p\" | head -1; }; t=$(g TryExec); [ -z \"$t\" ] || command -v \"$t\" >/dev/null || continue; [ \"$(g Hidden)$(g NoDisplay)\" = \"\" ] || continue; printf '%s\\t%s\\t%s\\n' \"$(g Name)\" \"$(g Exec)\" \"$(g DesktopNames)\"; done"]
        stdout: StdioCollector { onStreamFinished: root.sessions = text.trim().split("\n").filter(l => l).map(l => { const [n, e, d] = l.split("\t"); return { name: n, exec: e.replace(/ ?%[a-zA-Z]/g, ""), desktop: (d ?? "").replace(/;$/, "").replace(/;/g, ":") } }) }
    }
    readonly property int chosen: Math.max(0, sessions.findIndex(s => s.name === (last.session || who.session)))

    function fail(text) { busy = false; secret = ""; wrong = true; message = text ?? ""; emptied() }
    function submit(password) { if (busy) return; busy = true; wrong = false; message = ""; secret = password; Greetd.createSession(who.user) }
    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) { Greetd.respond(root.secret); root.secret = "" }
            else { if (message) root.message = message; Greetd.respond("") }
        }
        function onAuthFailure(message) { root.fail("") }
        function onError(error) { if (root.busy) root.fail(error) }      // the answer to a cancelled try is no news
        function onReadyToLaunch() {
            const s = root.sessions[root.chosen]      // greetd reads the profile and gives the line to a shell itself
            if (!s) { Greetd.cancelSession(); root.fail("No session found"); return }
            Greetd.launch([s.exec], ["XDG_SESSION_TYPE=wayland", "XDG_CURRENT_DESKTOP=" + s.desktop, "XDG_SESSION_DESKTOP=" + s.desktop.split(":")[0]], true)
        }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "avela-login"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: modelData === Quickshell.screens[0] ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "#1b1a19"
            LockFace {
                id: face; anchors.fill: parent; login: true
                picture: who.picture ? "file://" + who.picture : ""; user: who.user; fullName: who.fullName; avatar: who.avatar
                busy: root.busy; wrong: root.wrong; message: root.message
                sessions: root.sessions.map(s => s.name); session: root.chosen
                onSubmit: password => root.submit(password)
                onEdited: { root.wrong = false; root.message = "" }
                onSessionChanged: { const s = root.sessions[session]; if (s && session !== root.chosen) { last.session = s.name; memory.writeAdapter() } }
                onPower: what => Quickshell.execDetached(["systemctl", what])
                Component.onCompleted: focusInput()
                Connections { target: root; function onEmptied() { face.clear(); face.focusInput() } }
            }
        }
    }
}
