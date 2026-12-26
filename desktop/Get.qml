pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The programs offered in the welcome, which of them are wanted, and how far they are. session/get.py fetches them, also when the welcome is long closed.
Singleton {
    id: root
    // [what for, [id, name, with what if it goes by another name, megabytes to fetch] ...]
    readonly property var groups: [
        [T.tr("Messages"), ["com.rtosta.zapzap", "WhatsApp", "ZapZap", 146], ["org.telegram.desktop", "Telegram", "", 128], ["com.discordapp.Discord", "Discord", "", 253],
            ["com.github.IsmaelMartinez.teams_for_linux", "Teams", "Teams for Linux", 147], ["org.signal.Signal", "Signal", "", 158], ["us.zoom.Zoom", "Zoom", "", 311]],
        [T.tr("Games"), ["com.valvesoftware.Steam", "Steam", "", 36], ["com.usebottles.bottles", "Wine", T.tr("Bottles, for .exe files"), 195], ["com.heroicgameslauncher.hgl", "Epic Games", "Heroic", 324],
            ["net.lutris.Lutris", "Lutris", T.tr("Games from everywhere"), 334], ["org.prismlauncher.PrismLauncher", "Minecraft", "Prism Launcher", 42], ["org.vinegarhq.Sober", "Roblox", "Sober", 15]],
        [T.tr("Browser"), ["org.mozilla.firefox", "Firefox", "", 133], ["com.google.Chrome", "Chrome", "", 162], ["com.brave.Browser", "Brave", "", 237],
            ["com.microsoft.Edge", "Edge", "", 217], ["com.opera.Opera", "Opera", "", 204], ["com.vivaldi.Vivaldi", "Vivaldi", "", 219]],
        [T.tr("Music and pictures"), ["com.spotify.Client", "Spotify", "", 161], ["org.videolan.VLC", "VLC", T.tr("Plays every film"), 58], ["com.obsproject.Studio", "OBS Studio", T.tr("Records the screen"), 225],
            ["org.gimp.GIMP", "GIMP", T.tr("Edits pictures"), 103], ["org.kde.krita", "Krita", T.tr("For drawing"), 269], ["org.kde.kdenlive", "Kdenlive", T.tr("Cuts films"), 110]],
        [T.tr("Office"), ["org.libreoffice.LibreOffice", "LibreOffice", T.tr("Letters and tables"), 335], ["org.onlyoffice.desktopeditors", "OnlyOffice", T.tr("Like Word and Excel"), 439], ["org.mozilla.thunderbird", "Thunderbird", T.tr("E-mail"), 135],
            ["md.obsidian.Obsidian", "Obsidian", T.tr("Notes"), 238], ["com.slack.Slack", "Slack", "", 239], ["com.visualstudio.code", "VS Code", T.tr("For writing code"), 271]],
        [T.tr("Tools"), ["org.localsend.localsend_app", "LocalSend", T.tr("Files to your phone"), 23], ["org.qbittorrent.qBittorrent", "qBittorrent", "", 16], ["com.anydesk.Anydesk", "AnyDesk", T.tr("Help from afar"), 19],
            ["org.keepassxc.KeePassXC", "KeePassXC", T.tr("Keeps passwords"), 23], ["com.bitwarden.desktop", "Bitwarden", T.tr("Keeps passwords"), 215], ["com.dropbox.Client", "Dropbox", "", 90]]]
    // several at once with one press: [name, icon, ids]
    readonly property var sets: [
        [T.tr("Everyday"), "go-home", ["com.rtosta.zapzap", "org.telegram.desktop", "com.spotify.Client", "org.videolan.VLC"]],
        [T.tr("Playing"), "applications-games", ["com.discordapp.Discord", "com.valvesoftware.Steam", "com.usebottles.bottles", "com.heroicgameslauncher.hgl"]],
        [T.tr("School and work"), "applications-office", ["com.github.IsmaelMartinez.teams_for_linux", "us.zoom.Zoom", "org.libreoffice.LibreOffice", "org.mozilla.thunderbird"]],
        [T.tr("Creating"), "applications-graphics", ["com.obsproject.Studio", "org.gimp.GIMP", "org.kde.krita", "org.kde.kdenlive"]]]
    function open(set) { return set[2].filter(id => !there.includes(id) && !s.todo.includes(id) && !s.done.includes(id)) }      // what of it is still missing
    function whole(set) { const o = open(set); return o.length > 0 && o.every(id => wanted.includes(id)) }
    function take(set) { const o = open(set); wanted = whole(set) ? wanted.filter(id => !o.includes(id)) : [...wanted, ...o.filter(id => !wanted.includes(id))] }
    readonly property var all: [].concat(...groups.map(g => g.slice(1)))
    function name(id) { return all.find(a => a[0] === id)?.[1] ?? id }

    property var wanted: []      // ticked, not begun yet
    property var there: []
    property bool shared: true
    property string why: "look"  // it cannot be done, or nobody has looked yet
    readonly property real size: wanted.reduce((n, id) => n + all.find(a => a[0] === id)[3], wanted.length && !shared ? 700 : 0)
    function tick(id) { wanted = wanted.includes(id) ? wanted.filter(x => x !== id) : [...wanted, id] }
    function look() { if (!ask.running) ask.exec(["python3", "-I", helper, "list"]) }
    function start() { if (!wanted.length) return; run.exec(["python3", "-I", helper, "add", ...wanted]); wanted = [] }
    readonly property string helper: Prefs.folder + "/session/get.py"
    Process { id: ask; stdout: StdioCollector { onStreamFinished: { try { const d = JSON.parse(text); root.there = d.there; root.shared = d.shared; root.why = d.why } catch (e) { console.warn("programs:", e) } } } }
    Process { id: run; onExited: file.reload() }

    // ---- how far it is
    property var s: ({ todo: [], now: "", part: 0, done: [], failed: [], why: "", ended: 0 })
    readonly property bool running: s.todo.length > 0 && !s.why
    readonly property int count: s.done.length + s.failed.length + s.todo.length
    readonly property string word: !running ? "" : s.now ? T.tr("%1 is being fetched").replace("%1", name(s.now)) + (count > 1 ? "  ·  " + T.tr("%1 of %2").replace("%1", s.done.length + s.failed.length + 1).replace("%2", count) : "") : T.tr("Your programs are being fetched")
    readonly property bool later: !String(Quickshell.env("XDG_DATA_DIRS") ?? "").includes("flatpak/exports")      // Flatpak itself is new here: this login does not know its programs yet
    Timer { id: icons; interval: 500; onTriggered: Theme.painted() }      // the new one has a picture of its own
    Timer { interval: 60000; repeat: true; running: root.s.why === "offline" && root.s.todo.length > 0; onTriggered: run.exec(["python3", "-I", root.helper, "on"]) }      // until there is a network
    signal ended()
    FileView {
        id: file; path: Theme.home + "/.local/state/avela/get.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        property bool known: false
        onLoaded: {
            let d; try { d = JSON.parse(text()) } catch (e) { return }
            const was = known && !root.s.ended, more = known && d.done.length > root.s.done.length; root.s = d; if (more) icons.start()
            if (!known && d.todo.length && d.why !== "space") run.exec(["python3", "-I", root.helper, "on"])      // left over from last time
            known = true; if (was && d.ended) root.ended()
        }
        onLoadFailed: known = true
    }
}
