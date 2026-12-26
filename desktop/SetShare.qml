import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// Your look as one file, and the look of someone else: first shown, then put on.
SetCard {
    id: card
    readonly property var it: SetShared.look
    signal seen()      // it has grown: into sight with it
    onItChanged: if (it) grown.restart()
    Timer { id: grown; interval: 120; onTriggered: card.seen() }
    Component.onCompleted: if (it) grown.restart()
    function path(url) { return decodeURIComponent(url.toString().replace("file://", "")) }
    icon: "document-share"; title: T.tr("Share your look"); sub: T.tr("One file with your colours, icons and wallpaper")
    FileDialog { id: put; fileMode: FileDialog.SaveFile; title: T.tr("Share this look"); defaultSuffix: "avela-look"; nameFilters: [T.tr("A look of Avela") + " (*.avela-look)"]; currentFolder: Picture.link(Theme.home); selectedFile: Picture.link(Theme.home + "/" + T.tr("My look") + ".avela-look"); onAccepted: SetShared.save(card.path(selectedFile)) }
    FileDialog { id: get; title: T.tr("Open a look"); nameFilters: [T.tr("A look of Avela") + " (*.avela-look)"]; currentFolder: Picture.link(Theme.home); onAccepted: SetShared.show(card.path(selectedFile)) }

    component Fact: RowLayout {
        property string name; property string text
        default property alias more: row.data
        Layout.fillWidth: true; spacing: 10
        Text { text: parent.name; color: Theme.dim; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
        Text { visible: text !== ""; text: parent.text; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
        Row { id: row; visible: children.length > 0; spacing: 5 }
    }
    GridLayout {
        id: seen; visible: !!card.it; Layout.fillWidth: true; columns: width < 520 ? 1 : 2; columnSpacing: 22; rowSpacing: 14
        ClippingRectangle {
            Layout.preferredWidth: seen.columns === 1 ? seen.width : Math.round(seen.width * .55); Layout.preferredHeight: Math.round(Layout.preferredWidth * 9 / 16); radius: 12; color: Qt.alpha(Theme.ink, .05)
            Accessible.role: Accessible.Graphic; Accessible.name: T.tr("This is how it looks")
            SetDesk {
                width: parent.width; fine: true; window: true; tint: card.it?.accent ?? Theme.accent; bar: card.it?.bar ?? Prefs.bar; dock: card.it?.dock ?? Prefs.dock; weather: card.it?.weather ?? Prefs.weather
                mark: Theme.home + "/.local/state/avela/marks/" + (card.it?.mark ?? Colours.st.mark) + (["glass", "ice", "clear"].includes(card.it?.coat ?? Colours.st.coat) ? "-" + (card.it?.coat ?? Colours.st.coat) : "") + ".svg"; picture: card.it?.picture ? Picture.link(card.it.picture) : Picture.source
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 9
            Text { Layout.fillWidth: true; text: card.it?.name || T.tr("A look of Avela"); textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 18; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Fact { name: T.tr("Colours"); Repeater { model: card.it ? [...new Set([card.it.accent, ...Object.values(card.it.parts)])] : []; Rectangle { required property string modelData; width: 16; height: 16; radius: 8; color: modelData } } }
            Fact { visible: !!card.it?.style; name: T.tr("Icon style"); text: T.tr({ light: "Bright", dark: "Dark", clear: "Smooth glass", sharp: "Sharp glass", line: "Drawing" }[card.it?.style] ?? "Colourful") }
            Fact { visible: !!card.it?.surface; name: T.tr("Glass"); text: T.tr({ clear: "See-through", noisy: "Grainy", plain: "Off" }[card.it?.surface] ?? "Frosted") }
            Fact { visible: !!card.it?.widgets; name: T.tr("Widgets"); text: [...new Set((card.it?.widgets ?? []).map(w => Widgets.kind(w.kind)?.name).filter(n => n))].join(", ") }
            Fact { visible: !!card.it?.weather; name: T.tr("Weather on the desktop"); text: T.tr({ snow: "Snow", rain: "Rain" }[card.it?.weather] ?? "Off") }
            Text { visible: !card.it?.picture; Layout.fillWidth: true; text: T.tr("Your own wallpaper stays"); color: Theme.dim; font.pixelSize: 12; elide: Text.ElideRight }
            Text { Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("You can go back to your own afterwards."); color: Theme.dim; font.pixelSize: 12 }
            Row { spacing: 8; Layout.topMargin: 4
                SetPill { text: T.tr("Use this look"); on: true; usable: !SetShared.busy; onHit: SetShared.use() }
                SetPill { text: T.tr("Cancel"); usable: !SetShared.help.working; onHit: SetShared.drop() } }
        }
    }
    Flow {
        visible: !card.it; Layout.fillWidth: true; spacing: 8
        SetPill { text: T.tr("Share this look"); usable: !SetShared.busy; onHit: put.open() }
        SetPill { text: T.tr("Open a look"); usable: !SetShared.busy; onHit: get.open() }
        SetPill { visible: SetShared.back; text: T.tr("Back to mine"); usable: !SetShared.busy; onHit: SetShared.run(["back"]) }
    }
    SetNote { text: T.tr(SetShared.error) }
    SetNote { bad: false; text: T.tr(SetShared.good) }
}
