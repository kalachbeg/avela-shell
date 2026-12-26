import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Which program opens what.
SetPage {
    id: pg
    property var list: []
    property string open: ""      // the kind whose programs are shown
    property string error: ""
    function row(kind) { return list.find(r => r.kind === kind) ?? { kind: kind, now: "", apps: [] } }
    function pick(kind, id) { error = ""; list = list.map(r => r.kind === kind ? Object.assign({}, r, { now: id }) : r); SetHelp.programs.run(["set", kind, id]) }
    Component.onCompleted: SetHelp.programs.run(["list"])
    Connections { target: SetHelp.programs; function onSaid(args, d) { if (Array.isArray(d)) { if (!SetHelp.programs.working) pg.list = d } else { pg.error = d.error; if (args[0] === "set") SetHelp.programs.run(["list"]) } } }
    Connections { target: DesktopEntries.applications; function onValuesChanged() { SetHelp.programs.run(["list"]) } }      // something was installed or removed

    component Kinds: SetCard {
        id: card
        property var kinds: []      // [kind, name, icon while there is no program]
        Repeater {
            model: card.kinds
            ColumnLayout {
                id: kind
                required property var modelData
                readonly property var row: pg.row(modelData[0])
                readonly property var app: row.apps.find(a => a.id === row.now) ?? null
                readonly property bool open: pg.open === modelData[0] && change.visible
                Layout.fillWidth: true; spacing: 6
                RowLayout {
                    spacing: 12
                    SetFace { icon: kind.app?.icon || kind.modelData[2] }
                    SetLine {
                        text: T.tr(kind.modelData[1]); sub: !pg.list.length ? "" : !kind.row.apps.length ? T.tr("No program for this is installed") : kind.app ? kind.app.name + (kind.row.apps.length === 1 ? " · " + T.tr("the only one installed") : "") : T.tr("Not chosen yet")
                        SetPill { id: change; visible: kind.row.apps.length > 1 || kind.row.apps.length === 1 && !kind.app; text: T.tr("Change"); Accessible.name: T.tr("Change") + ": " + T.tr(kind.modelData[1]); on: kind.open; onHit: pg.open = kind.open ? "" : kind.modelData[0] }
                    }
                }
                Repeater {
                    model: kind.open ? kind.row.apps : []
                    SetRow { required property var modelData; icon: modelData.icon || "application-x-executable"; text: modelData.name; on: modelData.id === kind.row.now; onHit: pg.pick(kind.modelData[0], modelData.id); Keys.onEscapePressed: { change.forceActiveFocus(); pg.open = "" } }
                }
            }
        }
    }
    SetNote { text: T.tr(pg.error) }
    Kinds { icon: "applications-internet"; title: T.tr("Internet"); kinds: [["browser", "Browser", "internet-web-browser"], ["mail", "Mail", "internet-mail"]] }
    Kinds { icon: "applications-utilities"; title: T.tr("Tools"); kinds: [["files", "Files", "system-file-manager"], ["terminal", "Terminal", "utilities-terminal"], ["text", "Text editor", "accessories-text-editor"]] }
    Kinds { icon: "applications-multimedia"; title: T.tr("Pictures, sound and documents"); kinds: [["pictures", "Pictures", "image-x-generic"], ["music", "Music", "audio-x-generic"], ["video", "Video", "video-x-generic"], ["pdf", "PDF", "application-pdf"]] }
}
