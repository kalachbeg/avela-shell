//@ pragma UseQApplication
//@ pragma IconTheme Avela
//@ pragma AppId avela-settings
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "I18n.js" as T
import "Everyday.js" as Everyday

// The settings of Avela as a shell of its own. AVELA_PAGE=sound opens it on that page.
ShellRoot {
    id: root
    // [name, icon, text, what is on it, its file, the group that starts here]; only the page on show is read
    readonly property var pages: [
        ["network", "network-wireless", T.tr("Network"), T.tr("Cable, Wi-Fi and VPN"), "SetNetwork.qml", T.tr("Connections")],
        ["bluetooth", "preferences-system-bluetooth", "Bluetooth", T.tr("Headphones, mice and other wireless devices"), "SetBluetooth.qml"],
        ["screen", "video-display", T.tr("Display"), T.tr("Resolution, size and brightness"), "SetScreens.qml", T.tr("Devices")],
        ["sound", "audio-card", T.tr("Sound"), T.tr("Loudspeakers and microphone"), "SetSound.qml"],
        ["input", "input-mouse", T.tr("Mouse and keyboard"), T.tr("How the pointer moves and what the keys write"), "SetInput.qml"],
        ["look", "preferences-desktop-theme", T.tr("Appearance"), T.tr("Colours, icons and movement"), "SetLook.qml", T.tr("Personal")],
        ["wallpaper", "preferences-desktop-wallpaper", T.tr("Wallpaper image"), T.tr("The picture behind everything"), "SetWallpapers.qml"],
        ["desktop", "preferences-desktop-plasma", T.tr("Desktop"), T.tr("Bar, dock, weather and messages"), "SetDesktop.qml"],
        ["power", "preferences-system-power-management", T.tr("Power and sleep"), T.tr("When you are away, and what starts by itself"), "SetPower.qml", T.tr("Computer")],
        ["account", "preferences-system-users", T.tr("Your account"), T.tr("Picture, name, password and language"), "SetAccount.qml"],
        ["software", "applications-other", T.tr("Programs"), T.tr("What is installed, and how to remove it"), "SetSoftware.qml"],
        ["updates", "system-software-update", T.tr("Updates"), T.tr("New versions of your programs and your system, and the way back"), "SetUpdates.qml"],
        ["programs", "preferences-desktop-default-applications", T.tr("Default programs"), T.tr("What opens your files, links and mail"), "SetPrograms.qml", T.tr("Advanced")],
        ["printers", "printer", T.tr("Printers"), T.tr("What prints, and what waits to be printed"), "SetPrinters.qml"],
        ["pets", "preferences-desktop-emoticons", T.tr("Your pet"), T.tr("Animals on the dock and the top bar"), "SetPets.qml"],
        ["terminal", "utilities-terminal", T.tr("Terminal"), T.tr("The figure that greets you, and the font"), "SetTerminal.qml"],
        ["backup", "preferences-system-backup", T.tr("Backup"), T.tr("A second copy of your files on another disk"), "SetBackup.qml"],
        ["doctor", "help-browser", T.tr("What is wrong?"), T.tr("Finds out why something does not work"), "SetDoctor.qml"],
        ["about", "hwinfo", T.tr("System"), T.tr("How the computer is doing and what is in it"), "SetAbout.qml"],
        ["ready", "emblem-checked", T.tr("Ready to use"), T.tr("Whether anything important is missing"), "SetReady.qml"],
        ["command", "utilities-terminal", T.tr("Command line"), T.tr("For those who like to type"), "SetCommands.qml"]]
    function sign(page) { return page[0] === "command" ? page[1] : "preferences-avela-" + page[0] }      // it has none of its own yet
    // what is needed less often waits under "Advanced", which a click opens
    readonly property int basic: pages.findIndex(p => p[5] === T.tr("Advanced"))
    property bool more: page >= basic
    // what the search finds: [text, page]; the text is also the name of the line or card it leads to
    readonly property var words: [...pages.map(p => [p[2], p[0]]),
        ...["Volume of each program", "Equaliser", "Quiet microphone"].map(t => [T.tr(t), "sound"]),
        ...["Colours", "Strength of the colours", "Main colour", "Glass", ...(Prefs.surface === "plain" ? [] : ["See-through", "Transparency"]), "Icon style", "Start button", "Match the wallpaper", "Fine tuning", "Animations", "How fast", "Share your look", "Browsers"].map(t => [T.tr(t), "look"]), ...["Moving wallpaper", "Living pictures", "Your own video"].map(t => [T.tr(t), "wallpaper"]),
        ...["Window buttons", "Ready arrangements", "Top bar", "Dock", "Programs in the dock", "Weather on the desktop", "Night light", "Do not disturb", "Notifications", "Weather in the calendar", "Welcome"].map(t => [T.tr(t), "desktop"]),
        ...["Cats", "Other animals", "Hanging from the top bar", "Toys"].map(t => [T.tr(t), "pets"]),
        [T.tr("Colour of the picture"), "wallpaper"],
        [T.tr("Icons on the desktop"), "desktop"], [T.tr("Copy text from the screen"), "desktop"],
        ...["Focus", "Break afterwards", "Sound at the end", "Focused today", "Game mode", "By itself", "Pause the blur", "Full power", "Keep the screen on", "My games", "Logo", "Your picture in its place", "Reacts to the day", "Logo on the dock"].map(t => [T.tr(t), "desktop"]),
        [T.tr("Window previews"), "desktop"], [T.tr("Windows arrange themselves"), "desktop"], [T.tr("Light round the windows"), "desktop"], [T.tr("Magnifier"), "desktop"],
        ...["Resolution", "Pictures per second", "Size", "Brightness"].map(t => [T.tr(t), "screen"]), ...["Playback", "Microphone"].map(t => [T.tr(t), "sound"]), ["Wi-Fi", "network"], ...["Networks", "Cable"].map(t => [T.tr(t), "network"]), [T.tr("Devices"), "bluetooth"],
        ...["Mouse", "Pointer", "Pointer size", "Speed", "Acceleration", "Natural scrolling", "Touchpad", "Keyboard", "Another keyboard language"].map(t => [T.tr(t), "input"]), ...["Processor", "Graphics", "Memory", "Disk", "Kernel", "Uptime", "Your desktop from before", "Back to my old desktop", "Back to my old desktop, without Avela"].map(t => [T.tr(t), "about"]), [T.tr("Remove Avela"), "about"],
        ...[["Show the command beside a setting", "command"], ["Report a fault", "doctor"], ["Date and time", "account"], ["Other people on this computer", "account"], ["Easier to see, hear and type", "input"], ["New programs", "software"], ["Several screens", "screen"], ["Room on the disk", "about"]].map(w => [T.tr(w[0]), w[1]])]
    readonly property var moreWords: [...["Greeting in the terminal", "Figure", "Beside the figure", "Tip of the day", "Draw your own", "Font", "Behind the text"].map(t => [T.tr(t), "terminal"]), ...["No sound", "No internet", "Bluetooth does not work", "The picture is wrong", "The printer does not print", "The disk is full", "The computer is slow", "A program closes by itself", "Help"].map(t => [T.tr(t), "doctor"]),
        ...["Browser", "Mail", "Files", "Terminal", "Text editor", "Pictures", "Music", "Video", "PDF"].map(t => [T.tr(t), "programs"]), ...["Picture", "Name", "Password", "Language and formats"].map(t => [T.tr(t), "account"]), ["VPN", "network"],
        ...["Lock the screen", "Turn the screen off", "Go to sleep", "When you are away", "Speed and power use", "Battery", "Battery of wireless devices", "Start by themselves"].map(t => [T.tr(t), "power"]),
        ...["Remove programs", "Left behind"].map(t => [T.tr(t), "software"]), ...["Graphics driver", "Films and music", "Games from Steam", "Emoji", "Asian fonts", "Flathub"].map(t => [T.tr(t), "ready"]),
        ...["Where the backup goes", "What stays out", "Older backups", "Older versions of a file", "Remind me", "Start when the disk is plugged in", "Remove old backups"].map(t => [T.tr(t), "backup"]), ...["Go back", "Look for updates by itself"].map(t => [T.tr(t), "updates"])]
    readonly property real began: Date.now()
    property string want: (Quickshell.env("AVELA_PAGE") ?? "").split("/").slice(1).join("/")      // software/ID opens that program
    property int page: { const i = n => pages.findIndex(p => p[0] === n), p = i((Quickshell.env("AVELA_PAGE") ?? "").split("/")[0]); return p < 0 ? i("look") : p }
    readonly property var found: {
        const t = Everyday.tight(q.text); if (!t) return []
        const name = w => Everyday.tight(w[0]), hit = [...words, ...moreWords].filter(w => name(w).includes(t)).sort((a, b) => name(b).startsWith(t) - name(a).startsWith(t))
        return [...hit, ...Everyday.pages(q.text).map(p => pages.find(x => x[0] === p)).filter(p => p && !hit.some(w => w[0] === p[2])).map(p => [p[2], p[0]])]
    }
    onFoundChanged: at = 0
    property int at: 0      // the one Enter opens
    function open(way, text) {
        const [name, ...rest] = way.split("/"), i = pages.findIndex(p => p[0] === name); if (i < 0) return
        q.text = ""; want = rest.join("/"); page = i; hunt.stop(); if (want && place.item?.want !== undefined) place.item.want = want
        if (text && text !== pages[i][2]) { hunt.text = text; hunt.tries = 40; hunt.start() }
    }

    // the list at the left shows where you are
    onPageChanged: { if (page >= basic) more = true; Qt.callLater(() => rows.itemAt(page)?.sight()) }

    // ---- a found setting is brought into sight and lit for a moment
    function seek(item, ok) { for (const c of item.children) { if (!c.visible) continue; if (ok(c)) return c; const r = seek(c, ok); if (r) return r } return null }
    Timer {      // some lines come only after an answer from a helper
        id: hunt; property string text; property int tries; interval: 50; repeat: true
        onTriggered: {
            const hit = place.item && !(root.pages[root.page][0] === "look" && !Colours.st.mode) ? root.seek(place.item, c => c.lit !== undefined && (c.text ?? c.title) === text || c.lit !== undefined && c.title === text) : null
            if (hit) { stop(); place.item.show(hit, true); hit.lit = true; dim.item = hit; dim.restart() } else if (--tries <= 0) stop()
        }
    }
    Timer { id: dim; property Item item; interval: 1500; onTriggered: if (item) item.lit = false }

    // quickshell ipc -p <this file> call settings open sound   shows that page, and the window when it is behind or put away
    IpcHandler {
        target: "settings"
        function open(page: string): void { root.open(page); Quickshell.execDetached(["quickshell", "ipc", "-p", Prefs.folder + "/desktop/shell.qml", "call", "ui", "raise", "avela-settings"]) }
        function look(file: string): void { SetShared.show(file); open("look"); root.open("look", T.tr("Share your look")) }      // a double click on a file
        function page(): string { return root.pages[root.page][0] }
        // where a control stands in the window, by its English name, for tests: "x y width height"
        function where(name: string): string {
            const is = [name, T.tr(name), name.split(/(, |: | \(?\d+[%)]?$)/).map(T.tr).join("")]
            const hit = [place.item, side].reduce((h, i) => h ?? root.seek(i, c => c.activeFocusOnTab && is.includes(c.Accessible.name)) ?? root.seek(i, c => is.includes(c.Accessible.name) || is.includes(c.text)), null)
            if (!hit) return ""
            let p = hit; while (p && p !== place.item) p = p.parent
            if (p) p.show(hit, false)
            const r = hit.mapToItem(null, 0, 0, hit.width, hit.height); return [r.x, r.y, r.width, r.height].map(Math.round).join(" ")
        }
    }

    Component.onCompleted: { Quickshell.watchFiles = false; Qt.callLater(() => rows.itemAt(page)?.sight()); if (Quickshell.env("AVELA_LOOK")) { SetShared.show(Quickshell.env("AVELA_LOOK")); open("look", T.tr("Share your look")) } }      // an update of the files must not interrupt a screen change

    // finish what was clicked, then leave
    property bool leaving: false
    onLeavingChanged: if (SetKde.trial) SetKde.undo()
    property bool painting: false      // the colour engine is at work
    Connections { target: Colours; function onStChanged() { root.painting = true } function onRead() { root.painting = false } }
    readonly property bool done: leaving && !SetKde.busy && !SetKde.trial && !Night.busy && !painting && !SetHelp.working
    onDoneChanged: if (done) Qt.callLater(Qt.quit)

    function again() {
        Quickshell.execDetached({ command: ["sh", "-c", 'for i in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$2" 2>/dev/null || break; sleep .2; done; exec quickshell -n -p "$1"', "sh", Prefs.folder + "/desktop/settings.qml", String(Quickshell.processId)], environment: { AVELA_PAGE: root.pages[root.page][0] } })
        Qt.callLater(Qt.quit)
    }
    FloatingWindow {
        id: win
        implicitWidth: Math.min(1100, (Quickshell.screens[0]?.width ?? 1920) - 80); implicitHeight: Math.min(810, (Quickshell.screens[0]?.height ?? 1080) - 180); minimumSize: Qt.size(760, 520); title: T.tr("Settings"); color: Theme.sheer ? "transparent" : Qt.alpha(Theme.base, 1); surfaceFormat.opaque: false
        BackgroundEffect.blurRegion: Region { width: Theme.sheer ? win.width : 0; height: win.height }
        onClosed: root.leaving = true
        Rectangle { visible: Theme.sheer; width: side.width; height: parent.height; color: Theme.surface }      // beside the page more shows through
        Rectangle { visible: Theme.sheer; x: side.width; width: parent.width - x; height: parent.height; color: Qt.alpha(Theme.surface, (1 + Theme.surface.a) / 2) }
        Grain { anchors.fill: parent }
        Shortcut { sequences: ["Ctrl+F"]; onActivated: { q.input.forceActiveFocus(); q.input.selectAll() } }

        Rectangle {
            id: side; readonly property bool tight: win.height < 640; width: win.width < 900 ? 208 : 244; height: parent.height; color: Qt.alpha(Theme.ink, .035)
            Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Qt.alpha(Theme.ink, .05) }
            Rectangle {      // you and your computer
                id: who; x: 10; y: side.tight ? 8 : 12; width: parent.width - 20; height: 60; radius: 14; color: Qt.alpha(Theme.ink, near.containsMouse ? .07 : 0); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                Behavior on color { Tint {} }
                Accessible.role: Accessible.Button; Accessible.name: SetWho.name + ", " + SetWho.host; Accessible.onPressAction: root.open("account"); activeFocusOnTab: true; Accessible.focusable: true; Keys.onSpacePressed: root.open("account"); Keys.onReturnPressed: root.open("account")
                Rectangle { x: 7; anchors.verticalCenter: parent.verticalCenter; width: 46; height: 46; radius: 23; color: "transparent"; border { width: 2; color: Qt.alpha(Theme.accent, .6) }
                    ClippingRectangle {
                        anchors { fill: parent; margins: 4 } radius: 19; color: Qt.alpha(Theme.accent, .16)
                        Image { anchors.fill: parent; visible: SetWho.face !== ""; source: SetWho.face; sourceSize: Qt.size(96, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        Logo { anchors.centerIn: parent; width: 24; visible: SetWho.face === "" }
                    } }
                Column { x: 64; width: parent.width - 72; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                    Text { width: parent.width; text: SetWho.name; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; text: SetWho.host; color: Theme.dim; font.pixelSize: 12; elide: Text.ElideRight; textFormat: Text.PlainText } }
                MouseArea { id: near; anchors.fill: parent; hoverEnabled: true; onClicked: root.open("account") }
            }
            SetField {
                id: q; x: 14; y: side.tight ? 74 : 80; width: parent.width - 28; icon: "search-symbolic"; hint: T.tr("Search settings"); input.focus: true
                input.Keys.onEscapePressed: text = ""; onAccepted: if (root.found[root.at]) root.open(root.found[root.at][1], root.found[root.at][0])
                input.Keys.onDownPressed: root.at = Math.min(root.found.length - 1, root.at + 1); input.Keys.onUpPressed: root.at = Math.max(0, root.at - 1)
            }
            Flickable {
                id: names; onHeightChanged: rows.itemAt(root.page)?.sight()
                anchors { top: q.bottom; topMargin: 6; bottom: parent.bottom } x: 10; width: parent.width - 20; contentHeight: list.height + 8; clip: true; boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: list; width: parent.width; spacing: 2
                    Repeater {
                        id: rows; model: root.pages
                        Column {
                            id: entry
                            function sight() { nav.sight() }
                            required property var modelData
                            required property int index
                            width: parent.width
                            Text { visible: !!entry.modelData[5] && entry.index !== root.basic; x: 12; height: side.tight ? 22 : 30; verticalAlignment: Text.AlignBottom; bottomPadding: side.tight ? 3 : 5; text: entry.modelData[5] ?? ""; color: Theme.dim; font.pixelSize: 11; font.weight: Font.DemiBold }
                            Item {
                                visible: entry.index === root.basic; width: parent.width; height: side.tight ? 38 : 46
                                Rectangle {
                                    id: fold; y: parent.height - height - 2; width: parent.width; height: side.tight ? 28 : 34; radius: 12; border { width: activeFocus ? 2 : 0; color: Theme.ink } color: last.containsMouse ? Qt.alpha(Theme.ink, .06) : "transparent"
                                    function flip() { root.more = !root.more; if (root.more) Qt.callLater(() => names.contentY = Math.max(0, Math.min(names.contentHeight - names.height, entry.y))) }
                                    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: T.tr("Advanced"); Accessible.focusable: true; Accessible.onPressAction: flip()
                                    Keys.onSpacePressed: flip(); Keys.onReturnPressed: flip(); Keys.onEnterPressed: flip(); Keys.onDownPressed: nextItemInFocusChain().forceActiveFocus(); Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus()
                                    Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: T.tr("Advanced"); color: Theme.dim; font.pixelSize: 13; font.weight: Font.DemiBold }
                                    Icon { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } implicitSize: 16; name: root.more ? "go-down-symbolic" : "go-next-symbolic" }
                                    MouseArea { id: last; anchors.fill: parent; hoverEnabled: true; onClicked: fold.flip() }
                                }
                            }
                            Rectangle {
                                id: nav
                                visible: entry.index < root.basic || root.more
                                readonly property bool on: root.page === entry.index && !q.text
                                width: parent.width; height: side.tight ? 34 : 40; radius: 12; border { width: activeFocus ? 2 : 0; color: Theme.ink } color: on ? Theme.picked : over.containsMouse ? Qt.alpha(Theme.ink, .06) : "transparent"
                                Behavior on color { Tint {} }
                                activeFocusOnTab: true; Accessible.role: Accessible.PageTab; Accessible.name: entry.modelData[2]; Accessible.selectable: true; Accessible.selected: on; Accessible.focusable: true
                                Accessible.onPressAction: root.open(entry.modelData[0])
                                onActiveFocusChanged: if (activeFocus) sight()
                                function sight() { const y = mapToItem(names.contentItem, 0, 0).y; if (y < names.contentY + 30) names.contentY = Math.max(0, y - 30); else if (y + 46 > names.contentY + names.height) names.contentY = y + 46 - names.height }
                                Keys.onSpacePressed: root.open(entry.modelData[0]); Keys.onReturnPressed: root.open(entry.modelData[0]); Keys.onDownPressed: nextItemInFocusChain().forceActiveFocus(); Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(); Keys.onRightPressed: root.seek(place.item, c => c.activeFocusOnTab)?.forceActiveFocus()
                                Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; name: root.sign(entry.modelData); fallback: entry.modelData[1] }
                                Text { x: 46; width: parent.width - 54; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: entry.modelData[2]; color: Theme.ink; font.pixelSize: 14; font.weight: nav.on ? Font.DemiBold : Font.Normal }
                                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: root.open(entry.modelData[0]) }
                            }
                        }
                    }
                }
            }
            SetScroll { view: names }
        }
        Loader { x: side.width; width: parent.width - side.width; height: parent.height; active: q.text !== ""; sourceComponent: results; onLoaded: item.head = ["", "edit-find", T.tr("Search"), T.tr("Enter opens the marked one")] }
        Loader {
            id: place
            x: side.width; width: parent.width - side.width; height: parent.height; visible: !q.text; source: root.pages[root.page][4]
            // Avela was updated while this window was open: a page that no longer fits comes in a new copy, once
            onStatusChanged: if (status === Loader.Error && Date.now() - root.began > 8000) root.again()
            // so does any page when files are newer than this window and nothing is at work in it
            onSourceChanged: if (Date.now() - root.began > 8000) newer.running = true
            Process { id: newer; command: ["sh", "-c", 'sleep 1.5; cd "$1" && [ "$(pgrep -c -P "$2")" -le 1 ] && find desktop shell -newermt "@$3" -type f -name "*.[qj]*" -print -quit', "sh", Prefs.folder, String(Quickshell.processId), String(Math.floor(root.began / 1000))]; stdout: StdioCollector { onStreamFinished: if (text.trim()) root.again() } }
            onLoaded: { item.head = root.pages[root.page]; if (root.want && item.want !== undefined) item.want = root.want; if (item.follow) item.follow.connect(root.open); come.restart() }
            transform: Translate { id: shift }
            ParallelAnimation { id: come; Glide { target: place; property: "opacity"; from: 0; to: 1; duration: Theme.quick } Glide { target: shift; property: "y"; from: 10; to: 0 } }
        }
    }

    Component { id: results; SetPage {
        Repeater { model: root.found; SetRow {
            required property var modelData
            required property int index
            readonly property var where: root.pages.find(p => p[0] === modelData[1])
            link: true; on: root.at === index; icon: Quickshell.iconPath(root.sign(where), true) ? root.sign(where) : where[1]; text: modelData[0]; note: where[2] === modelData[0] ? "" : where[2]; onHit: root.open(modelData[1], modelData[0]) } }
        SetEmpty { visible: root.found.length === 0; icon: "edit-find"; title: T.tr("No results"); text: T.tr("Try another word, such as colour, sound or mouse.") } } }
}
