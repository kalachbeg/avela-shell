import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import "I18n.js" as T

// What can be chosen for one widget: design, lettering, colour, ground and size. For the panel on the desktop and for the settings.
ColumnLayout {
    id: me
    property var it: ({ kind: "clock", look: "thin", size: "m" })
    signal pick(var what)
    readonly property var kind: Widgets.kind(it.kind)
    readonly property bool own: Widgets.trait(it, "own")
    readonly property var choices: Widgets.sizes(it)
    spacing: 14

    component Head: Text { color: Theme.dim; font.pixelSize: 12; font.weight: Font.DemiBold; Layout.bottomMargin: -7 }
    component Tile: Rectangle {
        id: t
        property bool on: false
        property string name
        signal hit()
        radius: 11; color: on ? Qt.alpha(Theme.fill, .34) : area.containsMouse ? Qt.alpha(Theme.ink, .13) : Qt.alpha(Theme.ink, .07); border { width: activeFocus || on ? 2 : 0; color: activeFocus ? Theme.ink : Theme.accent }
        Behavior on color { Tint {} }
        activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: name; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.hit() }
        QQC.ToolTip.text: name; QQC.ToolTip.visible: area.containsMouse && t.width < 60; QQC.ToolTip.delay: 500
    }

    Head { visible: designs.visible; text: T.tr("Design") }
    SetChoice { id: designs; visible: me.kind.looks.length > 1; Layout.fillWidth: true; Layout.preferredWidth: 1; model: me.kind.looks.map(l => [l[0], l[1]]); value: me.it.look; onPick: v => me.pick({ look: v }) }

    Head { visible: !me.own; text: T.tr("Lettering") }
    GridLayout {
        id: faces; visible: !me.own; columns: 5; rowSpacing: 5; columnSpacing: 5; Layout.fillWidth: true
        Repeater {
            model: me.own ? [] : [{ id: "", name: T.tr("As designed") }, ...Faces.all]
            Tile {
                id: f
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 46; name: modelData.name; on: (me.it.face ?? "") === modelData.id; onHit: me.pick({ face: modelData.id || undefined })
                Text { anchors { horizontalCenter: parent.horizontalCenter; baseline: parent.top; baselineOffset: 26 } text: f.modelData.id ? "12" : "✦"; color: Theme.ink; font { family: Faces.family(f.modelData.id || "plain"); weight: Faces.weight(f.modelData.id || "plain"); variableAxes: Faces.axes(f.modelData.id, Faces.weight(f.modelData.id)); pixelSize: 20 } }
                Text { anchors { horizontalCenter: parent.horizontalCenter; baseline: parent.bottom; baselineOffset: -7 } width: parent.width - 2; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: f.name; color: Theme.dim; font.pixelSize: 10 }
            }
        }
    }

    Head { visible: !me.own; text: T.tr("Colour") }
    Row {
        visible: !me.own; spacing: 9
        Repeater {
            model: me.own ? [] : Widgets.tones
            Tile {
                id: c
                required property var modelData
                width: 30; height: 30; radius: 15; name: modelData[1]; on: (me.it.tone ?? "accent") === modelData[0]; color: "transparent"; onHit: me.pick({ tone: modelData[0] === "accent" ? undefined : modelData[0] })
                Rectangle { anchors { fill: parent; margins: c.on ? 5 : 2 } radius: width / 2; color: paint.colour; Behavior on anchors.margins { Glide { duration: Theme.quick } } }
                WidgetSkin { id: paint; it: Object.assign({}, me.it, { tone: c.modelData[0], ground: "solid" }) }
            }
        }
    }

    Head { visible: !me.own; text: T.tr("Ground") }
    RowLayout {
        visible: !me.own; spacing: 6; Layout.fillWidth: true
        Repeater {
            model: me.own ? [] : Widgets.grounds
            Tile {
                id: g
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 58; name: modelData[1]; on: Widgets.ground(me.it) === modelData[0]; onHit: me.pick({ ground: modelData[0] })
                WidgetSkin { id: look; it: Object.assign({}, me.it, { ground: g.modelData[0] }) }
                Rectangle {
                    x: 7; y: 7; width: parent.width - 14; height: 28; radius: 7; clip: true; color: look.ground === "glass" || look.ground === "none" ? Qt.alpha(Theme.accent, .3) : look.fill; border { width: 1; color: Theme.line }
                    Rectangle { visible: look.ground === "glass"; anchors { fill: parent; margins: 4 } radius: 5; color: Qt.alpha(Theme.base, .62); border { width: 1; color: Theme.edge } }
                    Text { anchors.centerIn: parent; text: "Aa"; color: look.ground === "none" ? Theme.ink : look.ink; font { pixelSize: 13; weight: Font.Bold } }
                }
                Text { anchors { horizontalCenter: parent.horizontalCenter; baseline: parent.bottom; baselineOffset: -7 } text: g.name; color: Theme.dim; font.pixelSize: 11 }
            }
        }
    }
    RowLayout {
        visible: me.choices.length > 1; spacing: 6; Layout.fillWidth: true
        Text { Layout.fillWidth: true; text: T.tr("Size"); color: Theme.dim; font.pixelSize: 12; font.weight: Font.DemiBold }
        Repeater { model: me.choices; SetPill { required property string modelData; choice: true; text: Widgets.names[modelData]; on: me.it.size === modelData; onHit: me.pick({ size: modelData }) } }
    }
}
