import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Whether the things most people need are there. It only looks and says what to do.
SetPage {
    id: pg
    property var d: ({ store: false, items: [] })
    property bool looked: false
    property string open: ""
    property string error: ""
    signal follow(string page)
    // [name, icon, what it is for]
    readonly property var about: ({
        graphics: ["Graphics driver", "video-display", "Draws everything you see"], codecs: ["Films and music", "video-x-generic", "Plays the usual kinds of films and songs"], steam: ["Games from Steam", "steam", "The shop and library for games"],
        printing: ["Printers", "printer", "Finds printers and sends them your pages"], emoji: ["Emoji", "face-smile", "The small pictures in messages"], cjk: ["Asian fonts", "preferences-desktop-font", "Chinese, Japanese and Korean writing"], flathub: ["Flathub", "plasmadiscover", "A big collection of programs for Linux"] })
    readonly property int missing: d.items.filter(i => i.there !== "yes").length
    function look() { SetHelp.ready.run(["list"]) }
    Component.onCompleted: look()
    Connections { target: SetHelp.ready; function onSaid(args, d) { pg.looked = true; if (d.items) pg.d = d; pg.error = d.error ?? "" } }

    SetNote { text: T.tr(pg.error) }
    SetCard {
        icon: pg.missing ? "dialog-information" : "emblem-checked"; title: !pg.looked ? T.tr("Searching") : pg.missing ? T.tr("Some things are missing") : T.tr("Everything is there")
        sub: T.tr("Nothing is installed by itself")
        corner: SetPill { text: T.tr("Look again"); usable: !SetHelp.ready.now; onHit: pg.look() }
        Repeater {
            model: ScriptModel { values: pg.d.items.map(i => i.key) }
            ColumnLayout {
                id: one
                required property string modelData
                readonly property var i: pg.d.items.find(x => x.key === modelData) ?? { there: "yes", text: "", hint: "", command: "" }
                readonly property var a: pg.about[modelData]
                readonly property bool shop: !!i.id && pg.d.store && i.there === "no"
                Layout.fillWidth: true; spacing: 10
                RowLayout {
                    spacing: 12
                    SetFace { icon: one.a[1]; lively: one.i.there === "yes" }
                    SetLine {
                        text: T.tr(one.a[0]); sub: one.i.hint ? T.tr(one.i.hint) : one.i.text || T.tr(one.a[2])
                        Text { visible: !act.visible; text: one.i.there === "yes" ? T.tr("Is there") : T.tr("Missing"); color: Theme.dim; font.pixelSize: 13 }
                        SetPill { id: act; visible: one.shop || one.i.command !== ""; text: one.shop ? T.tr("Show in the store") : T.tr("How to get it"); Accessible.name: text + ": " + T.tr(one.a[0]); on: pg.open === one.modelData
                            onHit: if (one.shop) Quickshell.execDetached(["xdg-open", "appstream://" + one.i.id]); else pg.open = on ? "" : one.modelData }
                    }
                }
                SetCommand { Layout.leftMargin: 56; text: pg.open === one.modelData ? one.i.command : ""; hint: one.modelData === "flathub" ? T.tr("Type this in a terminal:") : T.tr("Type this in a terminal. It asks for your password and also updates the system:") }
            }
        }
    }
    SetCard { SetRow { link: true; icon: "applications-other"; text: T.tr("Programs"); sub: T.tr("What is installed, and how to remove it"); onHit: pg.follow("software") } }
}
