import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T
import "Everyday.js" as Everyday

// What the launchpad finds: programs, pages of the settings, and files by name.
// Files are looked up only while you type: names in the home folder, five levels deep, nothing hidden, nothing kept.
Item {
    id: root
    property string text
    readonly property string q: text.trim()
    readonly property var programs: Search.find(q).slice(0, 14)
    readonly property var pages: {
        const t = Everyday.tight(q), name = p => Everyday.tight(p[0]); if (!t) return []
        const hit = places.filter(p => name(p).includes(t)).sort((a, b) => name(b).startsWith(t) - name(a).startsWith(t))
        return [...hit, ...Everyday.pages(q).map(n => places.find(p => p[1] === n)).filter(p => p && !hit.includes(p))].slice(0, 5)
    }
    property var files: []        // [path, isFolder]
    readonly property bool busy: wait.running || look.running || show.running
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }

    // [text, page, icon, a word on it, what to run instead of the page], the same pages as in settings.qml
    readonly property var places: {
        const look = "preferences-desktop-theme", desk = "preferences-desktop-plasma", scr = "video-display", snd = "audio-card", net = "network-wireless", bt = "preferences-system-bluetooth", inp = "input-mouse", pow = "preferences-system-power-management"
        return [["Appearance", "look", look], ["Colours", "look", look], ["Surfaces", "look", look], ["Animations", "look", look], ["Wallpaper image", "wallpaper", "preferences-desktop-wallpaper"], ["Desktop", "desktop", desk], ["Default programs", "programs", "preferences-desktop-default-applications"], ["Programs", "software", "applications-other"], ["Your account", "account", "preferences-system-users"], ["Password", "account", "preferences-system-users"], ["Language", "account", "preferences-system-users"], ["Updates", "updates", "system-software-update"], ["Backup", "backup", "preferences-system-backup"], ["Printers", "printers", "printer"], ["Top bar", "desktop", desk], ["Dock", "desktop", desk], ["Weather on the desktop", "desktop", desk],
            ["Night light", "desktop", desk], ["Do not disturb", "desktop", desk], ["Notifications", "desktop", desk], ["Display", "screen", scr], ["Resolution", "screen", scr], ["Brightness", "screen", scr], ["Sound", "sound", snd], ["Microphone", "sound", snd],
            ["Network", "network", net], ["Wi-Fi", "network", net], ["Bluetooth", "bluetooth", bt], ["Phone", "phone", "smartphone"], ["Mouse and keyboard", "input", inp], ["Natural scrolling", "input", inp], ["Keyboard", "input", "input-keyboard"], ["Power and sleep", "power", pow], ["Lock the screen", "power", "system-lock-screen"], ["Go to sleep", "power", pow], ["Start by themselves", "power", "system-run"], ["System", "about", "hwinfo"], ["Remove programs", "software", "applications-other"], ["Ready to use", "ready", "emblem-checked"],
            ...["What is wrong?", "No sound", "No internet", "Bluetooth does not work", "The picture is wrong", "The printer does not print", "The disk is full", "The computer is slow", "A program closes by itself", "Help"].map(t => [t, "doctor", "help-browser"]),
            ["Copy text from the screen", "desktop", "document-scan", "Draw a frame around the words and choose Extract Text", ReadText.ready ? ReadText.start : null]].map(p => [T.tr(p[0]), p[1], p[2], p[3] ? T.tr(p[3]) : "", p[4]])
    }

    onQChanged: { if (q.length === 1) ReadText.look(); look.running = false; look.got = []; files = files.filter(f => fits(f[0])); if (q.length > 1) wait.restart(); else { wait.stop(); files = [] } }
    function fits(path) { return q.length > 1 && fold(path.slice(path.lastIndexOf("/") + 1)).includes(fold(q)) }
    Timer { id: wait; interval: 170; onTriggered: look.start() }
    Process {
        id: look
        property var got: []
        function start() {
            got = []
            exec(["timeout", "2", "stdbuf", "-oL", "find", Theme.home, "-xdev", "-mindepth", "1", "-maxdepth", "5", "(", "-name", ".*", "-o", "-name", "node_modules", "-o", "-name", "__pycache__", "-o", "-name", "*\n*", ")", "-prune",
                "-o", "-iname", "*" + root.q.replace(/[\\*?\[\]]/g, "\\$&") + "*", "-printf", "%y %d %p\\n"])
        }
        stdout: SplitParser { onRead: line => {
            const m = line.match(/^(\S) (\d+) (.+)$/); if (!m || !root.fits(m[3]) || look.got.length >= 400) return
            look.got.push([m[3], m[1] === "d", Number(m[2])]); if (look.got.length === 400) look.running = false
            show.start()
        } }
        onExited: show.start()
    }
    Timer {
        id: show; interval: 40
        onTriggered: {
            const name = f => root.fold(f[0].slice(f[0].lastIndexOf("/") + 1)), q = root.fold(root.q), rank = f => (name(f).startsWith(q) ? 0 : 10) + f[2]
            root.files = look.got.filter(f => root.fits(f[0])).sort((a, b) => rank(a) - rank(b) || a[0].localeCompare(b[0])).slice(0, 5)
        }
    }
    function icon(f) {
        if (f[1]) return "folder"
        const end = f[0].slice(f[0].lastIndexOf(".") + 1).toLowerCase()
        const kinds = { "application-pdf": "pdf", "image-x-generic": "png jpg jpeg webp gif svg avif jxl bmp heic tiff", "video-x-generic": "mp4 mkv webm mov avi m4v", "audio-x-generic": "mp3 flac ogg wav m4a opus aac", "x-office-document": "doc docx odt rtf", "x-office-spreadsheet": "xls xlsx ods csv",
            "x-office-presentation": "ppt pptx odp", "application-zip": "zip 7z rar tar gz xz zst bz2", "text-html": "html htm", "text-css": "css", "application-json": "json", "text-markdown": "md", "text-x-python": "py", "application-x-shellscript": "sh fish", "text-javascript": "js ts", "application-x-cd-image": "iso img", "x-office-book": "epub" }
        for (const k in kinds) if (kinds[k].split(" ").includes(end)) return k
        return "text-x-generic"
    }
}
