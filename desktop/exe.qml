//@ pragma UseQApplication
//@ pragma IconTheme Avela
//@ pragma AppId avela-exe
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// A program for Windows was opened (AVELA_FILE): what it is and what can be done with it. It starts nothing without a click.
ShellRoot {
    id: root
    readonly property string file: Quickshell.env("AVELA_FILE") ?? ""
    property var d: null
    property string error: ""
    readonly property var linux: d?.linux ?? null
    readonly property bool windows: !!d?.kind
    readonly property string bottles: "com.usebottles.bottles"
    // without a store: Flatpak itself
    component Get: ColumnLayout {
        id: get; property string app; property bool mine: false
        visible: app !== ""; Layout.fillWidth: true; spacing: 10
        SetWait { visible: SetHelp.admin.working && get.mine; step: SetHelp.admin.step; word: T.tr("Installing. This can take a few minutes.") }
        SetWays { visible: !SetHelp.admin.working || !get.mine; root: false; usable: !SetHelp.admin.working; word: T.tr("Install it now"); command: get.app ? "flatpak install flathub " + get.app : ""; about: T.tr("flatpak looks after the programs that come from Flathub. install brings the one that is named."); onDone: { root.error = ""; get.mine = true; SetHelp.admin.run(["app", get.app]) } }
    }
    function shop(id) { Quickshell.execDetached(["xdg-open", "appstream://" + id]) }
    Component.onCompleted: { Quickshell.watchFiles = false; SetHelp.exe.run(["look", file]) }
    Connections {
        target: SetHelp.exe
        function onSaid(args, d) {
            if (args[0] === "look") { root.d = d; root.error = d.error ?? "" } else if (d.error) root.error = d.error; else Qt.quit()
        }
    }
    Connections { target: SetHelp.admin; function onSaid(args, d) { root.error = d.error ?? ""; if (!d.error) SetHelp.exe.run(["look", root.file]) } }      // it is there now
    component Say: Text { Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.15; visible: text !== ""; Accessible.role: Accessible.StaticText; Accessible.name: text }
    FloatingWindow {
        id: win
        implicitWidth: 560; implicitHeight: Math.min(720, body.implicitHeight + 48); minimumSize: Qt.size(420, 300); title: T.tr("Program for Windows"); color: Theme.surface; surfaceFormat.opaque: false
        BackgroundEffect.blurRegion: Region { width: Theme.sheer ? win.width : 0; height: win.height }
        Grain { anchors.fill: parent }
        onClosed: Qt.quit()
        Shortcut { sequences: ["Escape"]; onActivated: Qt.quit() }
        Flickable {
            id: view; anchors.fill: parent; contentHeight: body.implicitHeight + 48; clip: true; boundsBehavior: Flickable.StopAtBounds
            ColumnLayout {
                id: body; x: 24; y: 24; width: view.width - 48; spacing: 14
                RowLayout {
                    spacing: 14
                    SetFace { implicitWidth: 60; implicitHeight: 60; radius: 18; icon: "application-x-ms-dos-executable" }
                    ColumnLayout {
                        spacing: 2; Layout.fillWidth: true
                        Text { Layout.fillWidth: true; text: root.d?.name || root.d?.file || T.tr("Program for Windows"); textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 20; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; Accessible.role: Accessible.Heading; Accessible.name: text }
                        Say { text: [root.d?.name ? root.d.file : "", root.d?.version ?? ""].filter(x => x).join(" · "); elide: Text.ElideRight; maximumLineCount: 2 }
                        Say { text: root.d?.maker ? T.tr("The file says it is from") + " " + root.d.maker : "" }
                    }
                }
                SetNote { text: T.tr(root.error) }
                Say { visible: root.d !== null && !root.error; color: Theme.ink; font.pixelSize: 14
                    text: !root.windows ? T.tr("This is not a program for Windows, or the file is damaged.") : root.d.broken ? T.tr("This file is damaged, or it is a very old program for DOS.") : T.tr("This program is made for Windows. Linux cannot start it by itself.") }
                SetCard {
                    visible: root.linux !== null; icon: root.linux?.icon || "applications-other"; title: root.linux?.same ? T.tr("There is a version for Linux") : T.tr("There is something like it for Linux"); sub: T.tr("From Avela's own short list")
                    SetLine {
                        text: root.linux?.name ?? ""; sub: root.linux?.here ? T.tr("Already installed") : T.tr("It works better and gets its updates by itself")
                        SetPill { text: root.linux?.here ? T.tr("Start") : T.tr("Show in the store"); visible: !!root.linux?.here || !!root.d?.store; on: true
                            onHit: { if (root.linux.here) DesktopEntries.byId(root.linux.here.replace(/\.desktop$/, ""))?.execute(); else root.shop(root.linux.id); Qt.callLater(Qt.quit) } }
                    }
                    Get { app: root.linux && !root.linux.here && !root.d.store ? root.linux.id : "" }
                }
                SetCard {
                    visible: root.windows && !root.error; icon: "application-x-ms-dos-executable"; title: T.tr("Open it all the same"); sub: T.tr("Not every program works this way")
                    Say { color: Theme.warn; text: T.tr("Programs from the internet can harm your files. Open it only if you know where it comes from.") }
                    Repeater {
                        model: root.d?.with ?? []
                        SetLine { id: way; required property var modelData; icon: modelData.icon || "wine"; text: modelData.name; SetPill { text: T.tr("Open with it"); Accessible.name: text + ": " + way.text; usable: !SetHelp.exe.working; onHit: { root.error = ""; SetHelp.exe.run(["run", root.file, way.modelData.id]) } } }
                    }
                    SetLine {
                        visible: !root.d?.with.length; icon: "applications-other"; text: "Bottles"; sub: T.tr("Runs programs for Windows, each in a box of its own. It is not installed yet.")
                        SetPill { visible: !!root.d?.store; text: T.tr("Show in the store"); Accessible.name: text + ": Bottles"; onHit: root.shop(root.bottles) }
                    }
                    Get { app: root.d && !root.d.with.length && !root.d.store ? root.bottles : "" }
                    SetLine { visible: !!root.d?.steam; icon: "steam"; text: "Steam"; sub: T.tr("For games: in Steam choose Games, then Add a Non-Steam Game."); SetPill { text: T.tr("Open Steam"); onHit: Quickshell.execDetached(["xdg-open", "steam://open/games"]) } }
                }
                SetPill { Layout.alignment: Qt.AlignRight; text: T.tr("Close"); onHit: Qt.quit() }
            }
        }
    }
}
