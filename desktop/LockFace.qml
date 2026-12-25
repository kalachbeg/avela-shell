import QtQuick
import QtQuick.Effects
import QtQuick.Controls as QQC
import "I18n.js" as T

// The face of the lock screen and of the login screen. It only shows and reports; whoever uses it checks the password.
// KDE's lock screen uses this file too (lockscreen/), so nothing of Quickshell may be imported here.
Item {
    id: face
    property url picture
    property string user
    property string fullName
    property string avatar
    property string art         // folder with Avela's own pictures; without it the first letter stands for a missing picture
    property string sign        // the sign of the start button: a file, or a name in the icon theme
    property bool caps: false       // Caps Lock is on
    property string layout          // the keyboard layout, when there are several
    property int people: 1          // users to choose from
    property bool busy: false
    property bool wrong: false
    property string message
    property bool login: false
    property var sessions: []
    property int session: 0
    signal submit(string password)
    signal edited()
    signal power(string what)
    signal capsPressed()
    signal nextLayout()
    signal nextUser(int step)
    function clear() { field.text = "" }
    function focusInput() { field.forceActiveFocus() }

    property string sure: ""      // power button that waits for a second click
    property real shown: 0
    property real light: .5     // how bright the picture is, from 0 to 1; a bright one is darkened more
    readonly property bool note: said !== ""
    readonly property string said: [message !== "" ? message : wrong ? T.tr("Wrong password") : "", caps ? T.tr("Caps Lock is on") : ""].filter(s => s).join("  ·  ")
    readonly property bool typing: field.text !== ""
    readonly property string mood: busy ? "busy" : wrong ? "hot" : "calm"
    readonly property color bad: "#ff8a7a"
    readonly property string name: fullName || user
    property bool open: false       // no password is asked for: Enter is enough
    function send() { if (!busy && (field.text !== "" || login || open)) submit(field.text) }
    function next(step) { if (sessions.length > 1) session = (session + step + sessions.length) % sessions.length }
    onWrongChanged: if (wrong) { shake.restart(); focusInput() }
    onSureChanged: if (sure) calm.restart()
    Keys.onEscapePressed: { sure = ""; focusInput() }
    Component.onCompleted: { shown = 1; focusInput() }
    Behavior on shown { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    Behavior on light { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    Timer { id: calm; interval: 5000; onTriggered: face.sure = "" }
    Timer { id: clock; property date date: new Date(); interval: 1000; repeat: true; running: true; onTriggered: { const now = new Date(); if (now.getMinutes() !== date.getMinutes() || now - date > 60000) date = now } }

    component Ring: Rectangle { anchors.fill: parent; anchors.margins: -3; radius: height / 2; color: "transparent"; border { width: 1; color: Qt.alpha(Theme.accent, .7) } visible: parent.activeFocus }
    component Button: Round {
        activeFocusOnTab: true
        Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit(); Keys.onSpacePressed: hit()
        Behavior on color { ColorAnimation { duration: 120 } }
        HoverHandler { id: over }
        QQC.ToolTip.visible: over.hovered && !armed
        Ring {}
    }

    Rectangle { anchors.fill: parent; color: "#1b1a19" }
    Item {      // the picture, blurred at a low resolution and stretched: the same softness on every screen
        id: soft; anchors.fill: parent
        Item {
            readonly property real k: Math.max(1, face.height / 300)
            width: Math.ceil(face.width / k); height: Math.ceil(face.height / k); scale: k; transformOrigin: Item.TopLeft
            Image { id: pic; anchors.fill: parent; visible: false; property bool lost: false      // no picture, or one that cannot be read: the night forest
                readonly property string forest: face.art ? "file://" + face.art + "/wallpapers/avela-night-forest.jpg" : ""
                source: forest && (lost || face.picture.toString() === "") ? forest : face.picture; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(width * 2, height * 2); mipmap: true; onStatusChanged: { if (status === Image.Error) Qt.callLater(() => lost = true); probe.requestPaint() } }
            MultiEffect { anchors.fill: parent; visible: pic.status === Image.Ready; source: pic; blurEnabled: true; blur: 1; blurMax: 28; saturation: .25; autoPaddingEnabled: false }
        }
    }
    Rectangle {     // darker, most at the edges, so that light text can be read on any picture
        id: veil; anchors.fill: parent
        readonly property real a: .37 + .27 * face.light
        gradient: Gradient { GradientStop { position: 0; color: Qt.alpha("#191817", veil.a + .07) } GradientStop { position: .5; color: Qt.alpha("#191817", veil.a) } GradientStop { position: 1; color: Qt.alpha("#191817", veil.a + .09) } }
    }
    Canvas {
        id: probe; width: 16; height: 16; opacity: 0
        onPaint: {
            if (pic.status !== Image.Ready) { face.light = 0; return }
            const c = getContext("2d"); c.drawImage(pic, 0, 0, 16, 16)
            const d = c.getImageData(0, 0, 16, 16).data; let n = 0
            for (let i = 0; i < d.length; i += 4) n += .2126 * d[i] + .7152 * d[i + 1] + .0722 * d[i + 2]
            face.light = n / (d.length / 4 * 255)
        }
    }
    Image { anchors.fill: parent; source: "assets/grain.png"; fillMode: Image.Tile; smooth: false }      // fine grain against stripes in the soft colours
    MouseArea { anchors.fill: parent; onClicked: { face.sure = ""; face.focusInput() } }

    Column {
        id: time
        anchors { horizontalCenter: parent.horizontalCenter; bottom: card.top; bottomMargin: Math.round(face.height * .065) - (1 - face.shown) * 10 } opacity: face.shown
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: .3; shadowBlur: .7; shadowVerticalOffset: 2; blurMax: 24 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: Math.round(Math.max(72, Math.min(132, face.height * .1))); font.weight: Font.DemiBold; renderType: Text.NativeRendering }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, "dddd d. MMMM"); color: Theme.ink; opacity: .86; font.pixelSize: 18 }
    }

    Glass {
        id: card
        backdrop: soft; tint: Qt.alpha(Theme.base, .72)
        anchors.horizontalCenter: parent.horizontalCenter; y: Math.round(face.height * .59) - 134
        width: 360; height: face.note ? 268 : 240; opacity: face.shown; scale: .96 + .04 * face.shown
        transform: Translate { id: push }
        Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: push; property: "x"; to: -9; duration: 60; easing.type: Easing.OutCubic }
            NumberAnimation { target: push; property: "x"; to: 7; duration: 90; easing.type: Easing.InOutSine }
            NumberAnimation { target: push; property: "x"; to: -4; duration: 80; easing.type: Easing.InOutSine }
            NumberAnimation { target: push; property: "x"; to: 0; duration: 110; easing.type: Easing.OutCubic }
        }
        MouseArea { anchors.fill: parent; onClicked: face.focusInput() }

        Rectangle {     // the picture of the user, else Avela's own face, else the first letter
            id: head; anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 28 } width: 84; height: 84; radius: 42; color: own.shown ? Qt.alpha(Theme.accent, .2) : Theme.fill
            Text { anchors.centerIn: parent; visible: photo.status !== Image.Ready && !own.shown; text: face.name.charAt(0).toUpperCase(); color: Theme.dark; font.pixelSize: 34; font.weight: Font.DemiBold }
            Image { id: photo; anchors.fill: parent; visible: false; source: face.avatar === "" ? "" : face.avatar[0] === "/" ? "file://" + face.avatar : face.avatar; sourceSize: Qt.size(168, 168); fillMode: Image.PreserveAspectCrop; layer.enabled: true }
            Rectangle { id: round; anchors.fill: parent; radius: 42; visible: false; layer.enabled: true }
            MultiEffect { anchors.fill: parent; visible: photo.status === Image.Ready; source: photo; maskEnabled: true; maskSource: round; maskThresholdMin: .5; maskSpreadAtMin: 1 }
            Item {     // calm; busy while the password is checked; not amused by a wrong one
                id: own; anchors.fill: parent
                layer.enabled: shown; layer.smooth: true; layer.textureSize: Qt.size(252, 252)
                layer.effect: MultiEffect { maskEnabled: true; maskSource: round; maskThresholdMin: .5; maskSpreadAtMin: 1 }
                readonly property bool shown: face.art !== "" && photo.status !== Image.Ready && !broken
                property bool broken: false
                property bool rest: false       // the other two are read once the first one is there
                visible: shown
                Repeater {
                    model: [["calm", 120, 30, 740], ["busy", 150, 0, 790], ["hot", 60, 20, 880]]      // left, top and size of the square with the face
                    Image {
                        required property var modelData
                        required property int index
                        anchors.fill: parent; asynchronous: true; mipmap: true
                        source: own.shown && (index === 0 || own.rest) ? "file://" + face.art + "/mascot/" + modelData[0] + ".png" : ""
                        sourceClipRect: Qt.rect(modelData[1], modelData[2], modelData[3], modelData[3])
                        onStatusChanged: if (index === 0) { if (status === Image.Ready) own.rest = true; else if (status === Image.Error) own.broken = true }
                        opacity: face.mood === modelData[0] ? 1 : 0; visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: 350; easing.type: Easing.InOutSine } }
                    }
                }
            }
            Rectangle { anchors.fill: parent; radius: 42; color: "transparent"; border { width: 1; color: Qt.alpha(Theme.ink, .22) } }
        }
        Text { id: who; z: 1; anchors { top: head.bottom; topMargin: 14; left: parent.left; right: parent.right; margins: 22 } horizontalAlignment: Text.AlignHCenter; text: face.name; color: Theme.ink; font.pixelSize: 17; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Rectangle {     // several users: a click, Space or the arrows go to the next one
            id: swap; visible: face.people > 1 && !face.busy; anchors.centerIn: who; width: Math.min(who.width, who.contentWidth + 60); height: 32; radius: 16
            color: near.containsMouse ? Qt.alpha(Theme.ink, .12) : "transparent"; activeFocusOnTab: true
            Behavior on color { ColorAnimation { duration: 120 } }
            Accessible.role: Accessible.Button; Accessible.name: T.tr("Another user"); Accessible.description: face.name
            Keys.onReturnPressed: face.nextUser(1); Keys.onSpacePressed: face.nextUser(1); Keys.onDownPressed: face.nextUser(1); Keys.onUpPressed: face.nextUser(-1)
            Icon { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } implicitSize: 14; name: "go-down-symbolic"; opacity: .75 }
            MouseArea { id: near; anchors.fill: parent; hoverEnabled: true; onClicked: { face.nextUser(1); face.focusInput() } }
            QQC.ToolTip.text: T.tr("Another user"); QQC.ToolTip.visible: near.containsMouse; QQC.ToolTip.delay: 600
            Ring {}
        }

        Rectangle {
            id: pill; anchors { left: parent.left; right: parent.right; top: who.bottom; margins: 22; topMargin: 20 } height: 46; radius: 23
            color: Qt.alpha(Theme.ink, .12); border { width: 1; color: face.wrong ? face.bad : field.activeFocus ? Qt.alpha(Theme.accent, .5) : "transparent" }
            Behavior on border.color { ColorAnimation { duration: 160 } }
            TextInput {
                id: field; anchors { fill: parent; leftMargin: 20; rightMargin: tongue.visible ? 88 : 48 } verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password; passwordCharacter: "●"; passwordMaskDelay: 0; color: Theme.ink; font.pixelSize: 15; font.letterSpacing: text ? 2 : 0; clip: true; focus: true
                readOnly: face.busy; opacity: face.busy ? .5 : 1; selectByMouse: true; selectionColor: Theme.accent; selectedTextColor: Theme.dark
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase; activeFocusOnTab: true
                Accessible.role: Accessible.EditableText; Accessible.name: T.tr("Password"); Accessible.passwordEdit: true
                onTextEdited: face.edited()
                onAccepted: face.send()
                Keys.onEscapePressed: { face.sure = ""; if (text) { text = ""; face.edited() } }
                Keys.onPressed: e => { if (e.key === Qt.Key_CapsLock) face.capsPressed(); e.accepted = false }      // only this key: nothing may tell how a password is typed
                Keys.onReleased: e => { if (e.key === Qt.Key_CapsLock) face.capsPressed(); e.accepted = false }
                Behavior on opacity { NumberAnimation { duration: 120 } }
                Text { anchors.verticalCenter: parent.verticalCenter; visible: !field.text; text: T.tr("Password"); color: Theme.soft; font.pixelSize: 15 }
            }
            Rectangle {     // the keyboard layout; a password typed in the wrong one never fits
                id: tongue; visible: face.layout !== ""; anchors { right: go.left; rightMargin: 4; verticalCenter: parent.verticalCenter } width: 36; height: 26; radius: 13
                color: side.containsMouse ? Qt.alpha(Theme.ink, .14) : "transparent"; activeFocusOnTab: true
                Accessible.role: Accessible.Button; Accessible.name: T.tr("Keyboard layout") + ": " + face.layout
                Keys.onReturnPressed: face.nextLayout(); Keys.onSpacePressed: face.nextLayout()
                Text { anchors.centerIn: parent; width: parent.width - 6; horizontalAlignment: Text.AlignHCenter; text: face.layout; color: Theme.dim; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                MouseArea { id: side; anchors.fill: parent; hoverEnabled: true; onClicked: { face.nextLayout(); face.focusInput() } }
                QQC.ToolTip.text: T.tr("Keyboard layout"); QQC.ToolTip.visible: side.containsMouse; QQC.ToolTip.delay: 600
                Ring {}
            }
            Button {
                id: go; anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                icon: "go-next-symbolic"; tip: face.login ? T.tr("Log in") : T.tr("Unlock"); armed: field.text !== ""; visible: !face.busy
                onHit: face.send()
            }
            Item {      // waiting for the answer
                anchors.fill: go; visible: face.busy
                Accessible.role: Accessible.ProgressBar; Accessible.name: T.tr("Checking")
                Rectangle { anchors.centerIn: parent; width: 20; height: 20; radius: 10; color: "transparent"; border { width: 2; color: Qt.alpha(Theme.ink, .16) } }
                Item {
                    anchors.centerIn: parent; width: 20; height: 20
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: -1; width: 4; height: 4; radius: 2; color: Theme.accent }
                    RotationAnimator on rotation { running: face.busy; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                }
            }
        }
        Text {
            anchors { top: pill.bottom; topMargin: 11; left: parent.left; right: parent.right; margins: 22 } horizontalAlignment: Text.AlignHCenter
            opacity: face.note ? 1 : 0; text: face.said; color: face.wrong ? face.bad : Theme.dim
            font.pixelSize: 12; elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.AlertMessage; Accessible.name: text
        }
    }

    Text {
        anchors { horizontalCenter: bar.horizontalCenter; bottom: bar.top; bottomMargin: 10 } visible: face.login; opacity: face.sure ? 1 : 0
        text: face.sure + "?"; color: Theme.accent; font.pixelSize: 12; font.weight: Font.DemiBold; style: Text.Raised; styleColor: "#66000000"
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
    Icon { visible: face.sign !== "" && !face.login; opacity: .8 * face.shown; implicitSize: 28; name: face.sign; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Math.round(Math.max(28, face.height * .05)) } }
    Glass {     // only on the login screen: which session to start, and the power buttons
        id: bar
        backdrop: soft; visible: face.login; opacity: face.shown; radius: height / 2; width: row.width + 16; height: 52
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Math.round(Math.max(22, face.height * .042)) }
        Row {
            id: row; anchors.centerIn: parent; spacing: 6
            Item { visible: face.sign !== ""; width: 34; height: 36; Icon { anchors.centerIn: parent; implicitSize: 22; name: face.sign } }
            Rectangle {
                id: slot; visible: face.sessions.length > 0; height: 36; width: label.implicitWidth + (face.sessions.length > 1 ? 50 : 32); radius: 18
                color: over.containsMouse ? Qt.alpha(Theme.ink, .2) : Qt.alpha(Theme.ink, .12); activeFocusOnTab: true
                Behavior on color { ColorAnimation { duration: 120 } }
                Accessible.role: Accessible.Button; Accessible.name: T.tr("Session") + ": " + label.text
                Keys.onReturnPressed: face.next(1); Keys.onSpacePressed: face.next(1); Keys.onDownPressed: face.next(1); Keys.onUpPressed: face.next(-1)
                Text { id: label; x: 16; anchors.verticalCenter: parent.verticalCenter; text: face.sessions[face.session] ?? ""; color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; textFormat: Text.PlainText }
                Icon { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } visible: face.sessions.length > 1; implicitSize: 14; name: "go-down-symbolic"; opacity: .75 }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: { slot.forceActiveFocus(); face.next(1) } }
                QQC.ToolTip.text: T.tr("Session"); QQC.ToolTip.visible: over.containsMouse; QQC.ToolTip.delay: 600
                Ring {}
            }
            Repeater {      // the first click asks, the second one does it
                model: [["system-suspend-symbolic", T.tr("Sleep"), "suspend"], ["system-reboot-symbolic", T.tr("Restart"), "reboot"], ["system-shutdown-symbolic", T.tr("Shut down"), "poweroff"]]
                Button {
                    required property var modelData
                    icon: modelData[0]; tip: modelData[1]; armed: face.sure === tip
                    onHit: { if (armed) { face.sure = ""; face.power(modelData[2]) } else face.sure = tip }
                }
            }
        }
    }
}
