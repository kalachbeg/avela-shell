import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "I18n.js" as T

// The first start: a few calm steps, the desktop behind changes at once. Later: settings, or  quickshell ipc -p <folder> call ui toggle welcome
PanelWindow {
    id: win
    readonly property bool open: Ui.popup === "welcome"
    property real shown: 0
    property url mascot: "file://" + Prefs.folder + "/assets/mascot/calm.png"
    visible: open || shown > 0
    WlrLayershell.namespace: "avela-welcome"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region { width: win.open ? win.width : 0; height: win.open ? win.height : 0 }
    onOpenChanged: { if (open) { if (shown === 0) screen = Ui.screen ?? Windows.screen ?? Quickshell.screens[0]; step = 0; Colours.refresh() } shown = open ? 1 : 0 }
    Behavior on shown { NumberAnimation { duration: win.open ? 420 : 200; easing.type: Easing.OutCubic } }

    readonly property bool first: Prefs.ready && !Prefs.welcomed
    onFirstChanged: greet()
    Component.onCompleted: greet()
    Connections { target: Ui; function onLockedChanged() { win.greet() } }
    function greet() { if (first && !Ui.locked && Ui.popup === "") Ui.toggle("welcome", null) }

    property int step: 0
    readonly property bool styles: Colours.st.styles.length > 1      // nothing to choose without them
    readonly property int steps: styles ? 5 : 4
    function go(d) { if (step + d < 0) return; if (step + d >= steps) finish(); else step += d }
    function finish() { Prefs.set("welcomed", true); Ui.close() }

    Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.base, .3); opacity: win.shown }      // light, so that the desktop can be seen
    MouseArea { anchors.fill: parent }
    Loader { active: win.visible; anchors.fill: parent; focus: true; sourceComponent: face }

    Component { id: face; FocusScope {
        id: root; focus: true
        Component.onCompleted: next.forceActiveFocus()
        Keys.onEscapePressed: win.finish()
        Keys.onPressed: e => { if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Left && e.modifiers & Qt.AltModifier)) { win.go(-1); e.accepted = true } else if (e.key === Qt.Key_Right && e.modifiers & Qt.AltModifier) { win.go(1); e.accepted = true } }
        Connections { target: win; function onStepChanged() { next.forceActiveFocus() } }

        Item {
            id: card; anchors.centerIn: parent; width: Math.min(root.width - 40, 960); height: Math.min(root.height - 80, 580); opacity: win.shown; scale: .94 + .06 * win.shown
            Accessible.role: Accessible.Dialog; Accessible.name: T.tr("Welcome")
            readonly property int side: width > 760 ? 340 : 0
            Surface { anchors.fill: parent; radius: 28; color: Qt.alpha(Theme.base, .93) }
            ClippingRectangle {
                id: pane; width: card.side; height: parent.height; visible: width > 0; topLeftRadius: 28; bottomLeftRadius: 28; color: "transparent"
                Rectangle {     // a soft light in the chosen colour behind her
                    anchors.fill: parent
                    gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.accent, .05) } GradientStop { position: 1; color: Qt.alpha(Theme.accent, .36) } }
                }
                Image {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } width: 440; height: 440; source: win.mascot; sourceSize: Qt.size(880, 880); asynchronous: true; mipmap: true; fillMode: Image.PreserveAspectFit
                    opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 260 } }
                    transform: Translate { y: (1 - win.shown) * 26 }
                    Accessible.role: Accessible.Graphic; Accessible.name: T.tr("The mascot of Avela")
                }
                Text { x: 34; y: 34; text: "Avela"; color: Theme.ink; font.pixelSize: 30; font.weight: Font.DemiBold }
                Row {
                    x: 35; y: 84; spacing: 7
                    Repeater { model: win.steps; Rectangle { required property int index; width: win.step === index ? 26 : 8; height: 8; radius: 4; color: index <= win.step ? Theme.accent : Qt.alpha(Theme.ink, .22); Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } } Behavior on color { ColorAnimation { duration: 220 } } } }
                }
            }
            Item {
                id: body; anchors { left: pane.right; right: parent.right; top: parent.top; bottom: parent.bottom; leftMargin: 40; rightMargin: 40; topMargin: 40; bottomMargin: 30 }
                Repeater {
                    model: [
                        [T.tr("Hello") + (Login.fullName ? ", " + Login.fullName.split(" ")[0] : ""), T.tr("Nice to have you here. A few quick choices and the desktop looks the way you like. You can change all of it later in the settings."), hello],
                        [T.tr("Choose your colour"), T.tr("Bar, menus, folders and icons follow it at once."), colours],
                        [T.tr("How should icons look?"), T.tr("Every style takes on your colour."), icons],
                        [T.tr("Choose a wallpaper"), T.tr("Your own pictures are in the settings."), walls],
                        [T.tr("All set"), T.tr("Four things worth knowing:"), done]].filter(s => win.styles || s[2] !== icons)
                    FocusScope {
                        id: sheet
                        required property var modelData
                        required property int index
                        readonly property bool on: win.step === index
                        readonly property real gone: Math.max(-1, Math.min(1, index - at))
                        property real at: win.step
                        Behavior on at { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                        width: body.width; height: body.height - 62; x: gone * 46; opacity: Math.max(0, 1 - Math.abs(gone) * 1.8); visible: opacity > 0; enabled: on
                        Text { id: head; width: parent.width - (card.side ? 0 : 90); text: sheet.modelData[0]; color: Theme.ink; font.pixelSize: 28; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.Heading; Accessible.name: text }
                        Text { id: sub; anchors { top: head.bottom; topMargin: 8 } width: parent.width; text: sheet.modelData[1]; color: Theme.dim; font.pixelSize: 15; lineHeight: 1.25; wrapMode: Text.Wrap; textFormat: Text.PlainText }
                        Loader { anchors { top: sub.bottom; topMargin: 24; left: parent.left; right: parent.right; bottom: parent.bottom } sourceComponent: sheet.modelData[2]; active: sheet.visible }
                    }
                }
                WelcomeButton { id: skip; anchors { left: parent.left; leftMargin: -14; bottom: parent.bottom } quiet: true; text: T.tr("Skip"); visible: win.step < win.steps - 1; onHit: win.finish() }
                WelcomeButton { anchors { left: parent.left; leftMargin: -14; bottom: parent.bottom } quiet: true; text: T.tr("Is anything missing?"); visible: win.step === win.steps - 1; onHit: { win.finish(); Quickshell.execDetached([Prefs.folder + "/bin/avela", "settings", "ready"]) } }
                Row {
                    anchors { right: parent.right; bottom: parent.bottom } spacing: 10; layoutDirection: Qt.RightToLeft
                    WelcomeButton { id: next; focus: true; main: true; text: win.step === 0 ? T.tr("Let's start") : win.step === win.steps - 1 ? T.tr("Start using Avela") : T.tr("Continue"); onHit: win.go(1) }
                    WelcomeButton { text: T.tr("Back"); visible: win.step > 0; onHit: win.go(-1) }
                }
            }
        }
    } }

    Component { id: hello; Row {
        spacing: 12
        Repeater {
            model: [["preferences-desktop-color", T.tr("Colours")], ["preferences-desktop-icons", T.tr("Icons")], ["preferences-desktop-wallpaper", T.tr("Wallpaper image")]]
            Rectangle {
                required property var modelData
                width: (parent.width - 24) / 3; height: 150; radius: 22; border { width: 1; color: Theme.line }
                gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.ink, .08) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .03) } }
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 28; implicitSize: 60; name: parent.modelData[0] }
                Text { anchors { bottom: parent.bottom; bottomMargin: 20 } x: 8; width: parent.width - 16; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: parent.modelData[1]; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
            }
        }
    } }
    Component { id: colours; WelcomeColours {} }
    Component { id: icons; WelcomeIcons {} }
    Component { id: walls; WelcomeWallpapers {} }
    Component { id: done; Column {
        spacing: 10
        Repeater {
            model: [["Super", T.tr("opens all your programs. Type at once to search.")], ["Alt + Tab", T.tr("switches between windows.")], ["Super + Q", T.tr("closes the window in front.")], [T.tr("Right click"), T.tr("on a program keeps it in the dock.")]]
            Rectangle {
                id: tip; required property var modelData
                width: parent.width; height: 58; radius: 18; color: Qt.alpha(Theme.ink, .05); border { width: 1; color: Theme.line }
                Rectangle { id: cap; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 104; height: 32; radius: 10; color: Qt.alpha(Theme.accent, .18); border { width: 1; color: Qt.alpha(Theme.accent, .45) }
                    Text { anchors.centerIn: parent; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: tip.modelData[0]; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold } }
                Text { anchors { left: cap.right; leftMargin: 16; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: tip.modelData[1]; color: Theme.ink; font.pixelSize: 14; wrapMode: Text.Wrap }
            }
        }
    } }
}
