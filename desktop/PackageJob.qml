import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Installing updates and removing programs: asks for the password, and follows how far it is. The work itself is done by
// session/root/packages in a unit of its own, so it goes on when this window is closed, and is seen again when it opens.
Scope {
    id: root
    required property string kind      // "update" or "remove"
    readonly property string base: Quickshell.env("AVELA_ROOT") ?? ""      // a folder instead of the computer, for tests
    property bool there: false        // the part of root is installed
    property var state: ({})
    property bool asking: false       // the window for the password is open
    property bool refused: false      // it was closed, or the password was wrong
    property string error: ""         // it could not even begin
    property var result: null         // how the last one ended, until forget()
    readonly property bool mine: state.job === kind
    readonly property bool running: tries > 0 || !!state.started && !state.ended      // another kind of job counts too: only one can run
    signal done(var state)
    property real since: 0
    property int tries: 0             // begun, but nothing was heard of it yet
    function start(words) {
        if (asking || running) return
        forget(); asking = true; since = Date.now() / 1000; begin.exec(["pkexec", base + "/usr/local/lib/avela/packages", kind, ...words])
    }
    function look() { file.reload() }
    function forget() { refused = false; error = ""; result = null }
    function finish(d) { tries = 0; if (d.job === kind) { result = d; done(d) } }
    readonly property string never: T.tr("It could not be started. Nothing was changed.")
    Process {
        id: begin
        onExited: code => {
            root.asking = false; root.refused = code === 126 || code === 127
            if (code === 0) root.tries = 20
            else if (!root.refused) root.error = code === 3 ? T.tr("Something is being installed or removed already. Try again when it is done.") : root.never
            file.reload()
        }
    }
    Process { running: true; command: ["test", "-x", root.base + "/usr/local/lib/avela/packages"]; onExited: code => root.there = code === 0 }
    FileView {
        id: file; path: root.base + "/run/avela-packages/state.json"; printErrors: false; watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            let d; try { d = JSON.parse(text()) } catch (e) { return }
            const first = !root.state.started, was = !first && !root.state.ended, fresh = root.tries > 0 && d.started >= root.since
            if (root.tries > 0 && !fresh) return      // still the one from before
            root.state = d; if (fresh) root.tries = 0
            if (d.ended && (was || fresh)) root.finish(d); else if (d.ended && first && d.job === root.kind && Date.now() / 1000 - d.ended < 900) root.result = d      // ended while nobody looked
        }
    }
    Timer { interval: 600; repeat: true; running: root.running; onTriggered: { if (root.tries > 0 && --root.tries === 0) root.error = root.never; file.reload() } }
    // it may be killed from outside; then nobody writes an end
    property int lost: 0
    Timer { interval: 5000; repeat: true; running: root.running; onTriggered: alive.running = true }
    Process {
        id: alive; command: ["systemctl", "is-active", "--quiet", "avela-packages.service"]
        onExited: code => { if (code === 0) root.lost = 0; else if (root.running && !root.tries && ++root.lost > 1) { root.state = Object.assign({}, root.state, { ended: Date.now() / 1000, result: "failed", kind: "died" }); root.finish(root.state) } }
    }

    // ---- in plain words
    function amount(b) { return Qt.locale().formattedDataSize(b, b < 1048576 * 1024 ? 0 : 1, Locale.DataSizeTraditionalFormat) }
    readonly property string step: asking ? T.tr("Waiting for your password") : ({ check: T.tr("Looking whether it is safe"), lists: T.tr("Reading the lists"), download: T.tr("Downloading"), snapshot: T.tr("Making a way back"), install: T.tr("Installing"), remove: T.tr("Removing"), finish: T.tr("Finishing") })[state.phase] ?? ""
    // [what happened, what to do, a command to type if there is one]
    function words(s) {
        const d = s.detail ?? [], again = T.tr("Try again later.")
        switch (s.kind) {
        case "lock": return [T.tr("Another program is installing something"), T.tr("Wait until it is done and try again. If nothing is running, the mark was left behind by a crash or by going back to an earlier state. Then you can take it away in a terminal:"), "sudo rm " + d[0]]
        case "battery": return [T.tr("The battery is too low"), T.tr("It is at %1 %. Plug in the charger first.").replace("%1", d[0]), ""]
        case "space": return [T.tr("There is not enough room on the disk"), T.tr("%1 are needed and %2 are free. Empty the trash or remove something large.").replace("%1", amount(+d[0])).replace("%2", amount(+d[1])), ""]
        case "boot": return [T.tr("There is not enough room for the start files"), T.tr("The small part of the disk that starts the computer (%1) is almost full. A kernel you no longer use can be removed to make room.").replace("%1", d[0]), ""]
        case "keys": return [T.tr("A signature could not be checked"), T.tr("The keys on your computer are probably too old. Renew them in a terminal, which also installs the updates:"), "sudo pacman -Sy --needed archlinux-keyring && sudo pacman -Su"]
        case "damaged": return [T.tr("A package arrived damaged"), again, ""]
        case "skip": case "depends": return [T.tr("Some packages do not fit together right now"), T.tr("This usually solves itself within a day or two, when all of them are ready. Try again tomorrow."), ""]
        case "files": return [T.tr("A file is in the way"), T.tr("It lies where a package wants to put its own:") + " " + d.join(", "), ""]
        case "offline": return [T.tr("The servers cannot be reached"), T.tr("Check the network and try again."), ""]
        case "snapshot": return [T.tr("No way back could be made"), T.tr("The snapshot did not work, so nothing was begun."), ""]
        case "protected": return [T.tr("Your system needs this"), T.tr("%1 is never removed here.").replace("%1", d.join(", ")), ""]
        case "changed-list": case "not-installed": case "not-a-program": return [T.tr("Something has changed in the meantime"), T.tr("Look at the list again before you remove it."), ""]
        case "stopped": return [T.tr("It was stopped"), again, ""]
        case "question": return [T.tr("A question came up that only you can answer"), T.tr("Run it in a terminal, where you can read and answer it:"), kind === "update" ? "sudo pacman -Syu" : "sudo pacman -R " + (s.target ?? "")]
        case "died": return [T.tr("It ended unexpectedly"), again, ""]
        }
        return [T.tr("That did not work"), d.join("\n") || again, ""]
    }
}
