//@ pragma UseQApplication
//@ pragma IconTheme Avela
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import Quickshell.Wayland
import "I18n.js" as T

// The login screen: the face of the lock screen, with greetd behind it. greetd checks the password and starts the session.
ShellRoot {
    settings.watchFiles: false      // an update must not reload the running shell, least of all while locked
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string look: Quickshell.env("AVELA_LOGIN") || "/var/lib/avela-login/home/look"      // written by "avela-color login", copied by session/avela-login
    function own(file) { return file ? look + "/" + file.split("/").pop() : "" }      // only pictures from that folder, wherever the note points to
    readonly property string folder: Quickshell.env("AVELA_DIR") || "/usr/share/avela"
    property bool wrong: false
    property bool busy: false
    property bool leaving: false
    property bool blank: false
    property var asked: []      // users who turned out to have a password: only for them an empty field is certainly a slip. Even a cancelled question counts as a wrong try for PAM
    property string message: ""
    property string secret: ""
    property var sessions: []      // [{ name, exec, desktop }]
    signal emptied()

    // one screen is typed on: the first one, or where the pointer goes as long as nothing is typed
    property string moved: ""
    property bool typed: false
    readonly property string spot: Quickshell.screens.some(s => s.name === moved) ? moved : Quickshell.screens[0]?.name ?? ""
    function arrive(name) { if (!busy && !typed) moved = name }

    // who can log in: the one who set this screen up, and every other ordinary user of the computer
    property var others: []
    readonly property var people: others.map(p => p.name === who.user ? { name: p.name, full: who.fullName || p.full, avatar: own(who.avatar) || p.avatar } : p).sort((a, b) => (b.name === who.user) - (a.name === who.user))
    readonly property int person: Math.max(0, people.findIndex(p => p.name === last.user))
    readonly property string user: people[person]?.name ?? ""
    Process {
        running: true
        command: ["getent", "passwd"]
        stdout: StdioCollector { onStreamFinished: root.others = text.split("\n").map(l => l.split(":")).filter(p => p.length === 7 && p[2] >= 1000 && p[2] < 60000 && !/(nologin|false)$/.test(p[6]))
            .map(p => ({ name: p[0], full: p[4].split(",")[0], avatar: "/var/lib/AccountsService/icons/" + p[0] })) }
    }
    function pickUser(index) { if (busy || !people[index]) return; last.user = people[index].name; memory.writeAdapter(); wrong = false; message = ""; emptied() }
    function pickSession(index) { last.session = sessions[index]?.name ?? ""; memory.writeAdapter() }
    Loader { id: keys; source: "KeyState.qml" }      // KDE tells; without its parts the screen works, only the signs are missing

    // tells session/avela-login that this screen works: it is shown, somebody can log in and there is something to start
    readonly property string ready: Quickshell.env("AVELA_READY") ?? ""
    property bool shown: Quickshell.screens.length === 0
    Process { running: root.ready !== "" && root.shown && root.user !== "" && root.sessions.length > 0; command: ["touch", root.ready]; onExited: if (Quickshell.env("AVELA_TRY") === "1") Qt.quit() }

    FileView { path: root.look + "/who.json"; blockLoading: true; printErrors: false; JsonAdapter { id: who; property string user: ""; property string fullName: ""; property string avatar: ""; property string picture: ""; property string session: ""; property string sign: "" } }
    FileView { id: memory; path: root.home + "/last.json"; blockLoading: true; printErrors: false; JsonAdapter { id: last; property string session: ""; property string user: "" } }
    Process {
        running: true
        command: ["sh", "-c", "for f in /usr/share/wayland-sessions/*.desktop /usr/local/share/wayland-sessions/*.desktop; do [ -e \"$f\" ] || continue; g() { sed -n '/^\\[Desktop Entry\\]/,/^\\[Desktop [^E]/p' \"$f\" | sed -n \"s/^$1=//p\" | head -1; }; t=$(g TryExec); [ -z \"$t\" ] || command -v \"$t\" >/dev/null || continue; [ \"$(g Hidden)$(g NoDisplay)\" = \"\" ] || continue; printf '%s\\t%s\\t%s\\n' \"$(g Name)\" \"$(g Exec)\" \"$(g DesktopNames)\"; done"]
        stdout: StdioCollector { onStreamFinished: root.sessions = text.trim().split("\n").filter(l => l).map(l => { const [n, e, d] = l.split("\t"); return { name: n, exec: e.replace(/ ?%[a-zA-Z]/g, ""), desktop: (d ?? "").replace(/;$/, "").replace(/;/g, ":") } }) }
    }
    readonly property int chosen: Math.max(0, [last.session || who.session, "Avela", "Plasma (Wayland)"].map(n => sessions.findIndex(s => s.name === n)).find(i => i >= 0) ?? 0)

    function fail(text) { busy = leaving = false; secret = ""; wrong = true; message = text || message; emptied() }      // what was said before counts: "locked for 10 minutes"
    function submit(password) { if (busy || user === "") return; if (password === "" && asked.includes(user)) { message = T.tr("Type your password"); return } busy = true; wrong = false; message = ""; secret = password; blank = password === ""; Greetd.createSession(user) }
    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired && !root.asked.includes(root.user)) root.asked = root.asked.concat(root.user)
            if (responseRequired && root.blank) { Greetd.cancelSession(); root.busy = false; root.message = T.tr("Type your password") }
            else if (responseRequired) { Greetd.respond(root.secret); root.secret = "" }
            else { if (message) root.message += (root.message ? "\n" : "") + message; Greetd.respond("") }
        }
        function onAuthFailure(message) {
            const left = root.message.match(/\((\d+) minutes? left/)      // PAM says it in English only
            if (left) root.message = T.tr("Too many wrong passwords. Try again in %1 minutes.").replace("%1", left[1])
            root.fail("")
        }
        function onError(error) { if (root.busy) root.fail(error) }      // the answer to a cancelled try is no news
        function onReadyToLaunch() { if (root.sessions[root.chosen]) { root.leaving = true; out.start() } else { Greetd.cancelSession(); root.fail(T.tr("No desktop was found to start.")) } }
    }

    // the face goes first, then the desktop comes; greetd reads the profile and gives the line to a shell itself
    Timer {
        id: out; interval: Theme.go
        onTriggered: { const s = root.sessions[root.chosen]; Greetd.launch([s.exec], ["XDG_SESSION_TYPE=wayland", "XDG_CURRENT_DESKTOP=" + s.desktop, "XDG_SESSION_DESKTOP=" + s.desktop.split(":")[0]], true) }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "avela-login"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: face.here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "#1b1a19"
            Timer { interval: 400; running: win.backingWindowVisible; onTriggered: root.shown = true }
            LockFace {
                id: face; anchors.fill: parent; login: true; here: win.modelData.name === root.spot; leaving: root.leaving
                picture: who.picture ? "file://" + root.own(who.picture) : ""; user: root.user; fullName: root.people[root.person]?.full ?? ""; avatar: root.people[root.person]?.avatar ?? ""
                art: root.folder + "/assets"; sign: root.own(who.sign) || root.folder + "/color/templates/marks/pear.svg"; caps: keys.item?.caps ?? false; layout: keys.item?.layout ?? ""; people: root.people.map(p => p.full || p.name); person: root.person
                busy: root.busy; wrong: root.wrong; message: root.message
                sessions: root.sessions.map(s => s.name); session: root.chosen
                onSubmit: password => root.submit(password)
                onArrived: root.arrive(win.modelData.name)
                onTypingChanged: if (here) root.typed = typing
                onNextLayout: keys.item?.next()
                onPickUser: index => root.pickUser(index)
                onEdited: { root.wrong = false; root.message = "" }
                onPickSession: index => root.pickSession(index)
                onPower: what => Quickshell.execDetached(["systemctl", what])
                Component.onCompleted: focusInput()
                Connections { target: root; function onEmptied() { face.clear(); face.focusInput() } }
            }
        }
    }
}
