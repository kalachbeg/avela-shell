import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The terminal: the figure that greets, and what stands beside it.
SetPage {
    id: pg
    readonly property var st: Pets.st
    readonly property var kept: Pets.kept
    readonly property bool pet: Pets.greeting === "pet"
    readonly property bool letters: kept.drawing === "letters"
    readonly property bool own: (kept.colours ?? "").startsWith("#")
    readonly property string face: Pets.asked.font ?? st.font ?? "monospace"
    readonly property int size: Pets.asked.fontSize ?? st.fontSize ?? 11
    property string made      // the file of your own figure
    function name(f) { return f === "hello" ? T.tr("Greeting") : (st.facts ?? []).find(x => x[0] === f)?.[1] ?? f }
    Connections { target: Pets; function onAdded(file) { pg.made = file; Start.go(["xdg-open", file]) } }
    Connections { target: Qt.application; function onStateChanged() { if (Qt.application.state === Qt.ApplicationActive && Pets.list.some(f => f.own)) Pets.look() } }      // back from drawing

    SetCard { icon: "utilities-terminal"; title: T.tr("Greeting in the terminal"); sub: T.tr("The sign of Avela or a little figure, with a few facts beside it")
        Rectangle {      // how it will look
            visible: Pets.greeting !== "before"; Layout.fillWidth: true; implicitHeight: Math.max(150, inside.height + 36); radius: 12; color: pg.st.ground ?? Theme.base; border { width: 1; color: Theme.line } clip: true
            Accessible.role: Accessible.Graphic; Accessible.name: T.tr("Greeting in the terminal")
            TextMetrics { id: cell; font { family: pg.face; pixelSize: Math.round(pg.size * 1.25) } text: "M" }
            component Say: Text { property bool strong: false; textFormat: Text.PlainText; color: strong ? fig.it?.colours.a ?? Theme.accent : pg.st.ink ?? Theme.ink; font { family: pg.face; pixelSize: cell.font.pixelSize; bold: strong } }
            Column {
                id: inside; x: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                Row {
                    visible: pg.pet; spacing: cell.advanceWidth * 3
                    PetFigure { id: fig; anchors.verticalCenter: parent.verticalCenter; large: pg.kept.size === "large"; moving: pg.kept.movement !== "off"; font: pg.face; width: (it?.w ?? 16) * cell.advanceWidth; height: (it?.h ?? 8) * cell.advanceWidth * 2 }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Repeater { model: (pg.kept.facts ?? []).filter(f => pg.st.now?.[f])
                            Row { id: fact; required property string modelData; readonly property bool hello: modelData === "hello"; Say { visible: !fact.hello; width: cell.advanceWidth * 14; text: fact.modelData === "dots" ? "" : pg.name(fact.modelData); color: fig.it?.colours.a ?? Theme.accent } Say { text: pg.st.now[fact.modelData]; strong: fact.hello } } }
                    }
                }
                Row { visible: pg.pet && !!pg.kept.tip && !!pg.st.tips?.length; spacing: cell.advanceWidth * 2; readonly property var one: (pg.st.tips?.[0] ?? "|").split("|"); Say { text: pg.st.words?.tip ?? "" } Say { text: parent.one[0]; color: fig.it?.colours.a ?? Theme.accent } Say { text: parent.one[1] } }
                Row { Say { text: "> "; color: fig.it?.colours.a ?? Theme.accent } Rectangle { width: cell.advanceWidth; height: cell.font.pixelSize * 1.2; color: pg.st.ink ?? Theme.ink; opacity: .8 } }
            }
        }
        SetLine { text: T.tr("Greeting"); SetChoice { model: [["before", T.tr("Avela's sign")], ["pet", T.tr("A sign or a figure")], ["none", T.tr("Nothing")]]; value: Pets.greeting; onPick: v => Pets.set("greeting", v) } }
        SetLine { visible: pg.pet && pg.st.konsole === false; text: T.tr("Konsole opens with another profile"); sub: T.tr("The greeting belongs to the profile Avela"); SetPill { text: T.tr("Use it"); onHit: Pets.run("konsole") } }
        SetNote { bad: false; text: pg.pet && pg.st.greeter?.length ? T.tr("%1 greets you as well, from %2. Then the figure stands still.").replace("%1", pg.st.greeter[0]).replace("%2", pg.st.greeter[1]) : "" }
    }
    SetCard { visible: pg.pet; icon: "avela-start"; title: T.tr("Figure"); sub: T.tr("Click one to take it")
        Text { text: T.tr("Signs of systems"); color: Theme.dim; font.pixelSize: 13 }
        PetGallery { Layout.fillWidth: true; signs: true; most: allSigns.on ? 99 : Math.max(5, columns) }
        SetPill { id: allSigns; text: T.tr(on ? "Show fewer" : "Show all"); onHit: on = !on }
        Text { text: T.tr("Little figures"); color: Theme.dim; font.pixelSize: 13; Layout.topMargin: 6 }
        PetGallery { Layout.fillWidth: true }
        SetLine { text: T.tr("Size"); SetChoice { model: [["small", T.tr("Small")], ["large", T.tr("Large")]]; value: pg.kept.size; onPick: v => Pets.set("size", v) } }
        SetLine { text: T.tr("Drawn with"); SetChoice { model: [["points", T.tr("Blocks")], ["letters", T.tr("Letters")]]; value: pg.kept.drawing; onPick: v => Pets.set("drawing", v) } }
        SetLine { text: T.tr("Movement"); sub: T.tr("It stops as soon as you type"); SetChoice { model: [["off", T.tr("Off")], ["once", T.tr("Once")], ["long", T.tr("Longer")]]; value: pg.kept.movement; onPick: v => Pets.set("movement", v) } }
        SetLine { text: T.tr("Colour"); SetChoice { model: [["follow", T.tr("As the terminal")], ["natural", T.tr("Natural")], ["own", T.tr("Own colour")]]; value: pg.own ? "own" : pg.kept.colours; onPick: v => Pets.set("colours", v === "own" ? String(Colours.st.palette[0]?.[0] ?? Theme.accent).slice(0, 7) : v) } }
        GridLayout {
            visible: pg.own; Layout.fillWidth: true; columnSpacing: 2; rowSpacing: 4; uniformCellWidths: true; columns: pg.wide < 520 ? 5 : 10
            Repeater { model: pg.own ? Colours.st.palette : []
                MouseArea {
                    id: sw; required property var modelData
                    readonly property bool current: Qt.colorEqual(pg.kept.colours, modelData[0])
                    Layout.fillWidth: true; Layout.preferredWidth: 40; implicitHeight: 44; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr(modelData[1]); Accessible.checkable: true; Accessible.checked: current; Accessible.focusable: true; Accessible.onPressAction: pick()
                    Keys.onSpacePressed: pick(); Keys.onReturnPressed: pick(); onClicked: pick()
                    function pick() { if (!current) Pets.set("colours", modelData[0]) }
                    Rectangle { anchors.centerIn: dot; width: 42; height: 42; radius: 21; color: "transparent"; border { width: 2; color: sw.activeFocus ? Theme.ink : sw.modelData[0] } visible: sw.current || sw.activeFocus }
                    Rectangle { id: dot; anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 32; height: 32; radius: 16; color: sw.modelData[0]; Icon { anchors.centerIn: parent; implicitSize: 16; name: "checkmark-symbolic"; dark: true; visible: sw.current } }
                }
            }
        }
        SetLine { text: T.tr("Draw your own"); sub: pg.made ? pg.made.replace(Quickshell.env("HOME"), "~") : T.tr("A text file with an example, it explains itself"); SetPill { text: T.tr("Add"); onHit: Pets.run("add") } }
        SetNote { text: pg.st.broken?.length ? T.tr("Cannot be read: %1").replace("%1", pg.st.broken.join(", ")) : "" }
    }
    SetCard { visible: pg.pet; icon: "dialog-information"; title: T.tr("Beside the figure"); sub: T.tr("In the order you turn them on")
        Flow { Layout.fillWidth: true; spacing: 6
            Repeater { model: [...(pg.kept.facts ?? []), ...(pg.st.facts ?? []).map(f => f[0]).filter(f => !(pg.kept.facts ?? []).includes(f))]
                SetPill { required property string modelData; text: pg.name(modelData); on: pg.kept.facts.includes(modelData); Accessible.role: Accessible.CheckBox; Accessible.checkable: true; Accessible.checked: on; onHit: Pets.set("facts", on ? pg.kept.facts.filter(f => f !== modelData) : [...pg.kept.facts, modelData]) } } }
        SetLine { visible: !!pg.kept.facts?.includes("hello"); text: T.tr("Your own words"); sub: T.tr("Empty: good morning, good evening"); SetField { id: words; Layout.preferredWidth: 240; hint: pg.st.now?.hello ?? ""; text: pg.kept.hello ?? ""; input.maximumLength: 60; input.onEditingFinished: if (text !== (pg.kept.hello ?? "")) Pets.set("hello", text) } }
        SetLine { visible: !!pg.kept.facts?.includes("hello") && !pg.kept.hello; text: T.tr("With your name"); SetSwitch { name: T.tr("With your name"); on: pg.kept.name ?? true; onHit: Pets.set("name", !on) } }
        SetLine { text: T.tr("Tip of the day"); sub: T.tr("Something useful to know about the terminal"); SetSwitch { name: T.tr("Tip of the day"); on: pg.kept.tip ?? true; onHit: Pets.set("tip", !on) } }
    }
    SetBehind {}
    SetCard { icon: "preferences-desktop-font"; title: T.tr("Font"); sub: T.tr("New windows use it")
        SetLine { text: T.tr("Size"); SetPill { text: "−"; usable: pg.size > 6; Accessible.name: T.tr("Smaller"); onHit: Pets.set("fontSize", pg.size - 1) } Text { text: pg.size; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter; Layout.preferredWidth: 24 } SetPill { text: "+"; usable: pg.size < 32; Accessible.name: T.tr("Larger"); onHit: Pets.set("fontSize", pg.size + 1) } }
        Flow { Layout.fillWidth: true; spacing: 6; Repeater { model: pg.st.fonts ?? []; SetPill { required property string modelData; choice: true; text: modelData; on: pg.face === modelData; onHit: Pets.set("font", modelData) } } }
    }
}
