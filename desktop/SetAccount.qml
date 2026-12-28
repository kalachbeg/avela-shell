import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "I18n.js" as T

// Who you are: picture, name, password and language.
SetPage {
    id: pg
    function speak(l) { Prefs.set("language", ""); act(["language", l]) }      // what the first start chose for Avela alone gives way
    property var d: ({ user: "", name: "", service: true, face: false, wallet: false, languages: [], more: [], language: "", now: "" })
    property bool ready: false
    property url fresh: ""      // a picture that was chosen but is not in use yet
    property string error: ""     // about the picture or the name
    property string trouble: ""   // about the password
    property bool changed: false
    readonly property var help: SetHelp.account
    function act(args, secret) { error = ""; help.run(args, secret) }
    Component.onCompleted: help.run(["info"])
    Connections {
        target: pg.help
        function onSaid(args, d) {
            if (d.languages) { pg.d = d; if (!pg.ready || args[0] === "name" && !d.error) name.text = d.name; pg.ready = true }
            if (args[0] === "password") { pg.trouble = d.error ?? ""; pg.changed = !d.error; if (d.error) old.input.forceActiveFocus() } else pg.error = d.error ?? ""
            if (/face|name/.test(args[0]) && !d.error) Prefs.set("me", String(Date.now()))      // the shell looks again too
        }
    }
    FileDialog { id: ask; title: T.tr("Choose a picture"); nameFilters: [T.tr("Pictures") + " (*.png *.jpg *.jpeg *.webp *.jxl *.avif)"]; onAccepted: { pg.error = ""; stage.zoom = 1; stage.px = .5; stage.py = .5; pg.fresh = selectedFile } }

    Rectangle {
        Layout.fillWidth: true; implicitHeight: 148; radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, .5) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(Theme.accent, .46) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .05) } }
        Rectangle {
            id: ring; x: 20; anchors.verticalCenter: parent.verticalCenter; width: 108; height: 108; radius: 54; color: "transparent"; border { width: 3; color: Qt.alpha(Theme.accent, .6) }
            ClippingRectangle {
                anchors { fill: parent; margins: 6 } radius: 48; color: Qt.alpha(Theme.accent, .16); Accessible.role: Accessible.Graphic; Accessible.name: T.tr("Your picture")
                Image { anchors.fill: parent; visible: SetWho.face !== ""; source: SetWho.face; sourceSize: Qt.size(256, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                Logo { anchors.centerIn: parent; width: 56; visible: SetWho.face === "" }
            }
        }
        Column {
            anchors { left: ring.right; leftMargin: 22; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } spacing: 2
            Text { width: parent.width; text: SetWho.name; color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: Quickshell.env("USER") + "  ·  " + SetWho.host; color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
            Row {
                topPadding: 10; spacing: 6
                SetPill { text: T.tr("Choose a picture"); usable: !pg.help.working; onHit: ask.open() }
                SetSure { visible: pg.d.face; usable: !pg.help.working; word: T.tr("Remove picture"); onDone: { pg.fresh = ""; pg.act(["noface"]) } }
            }
        }
    }
    SetNote { text: T.tr(pg.error) }
    SetFaces { visible: pg.fresh == "" }
    SetCard {
        visible: pg.fresh != ""; icon: "camera-photo"; title: T.tr("Picture"); sub: T.tr("Drag it until the face is in the middle")
        RowLayout {
            Layout.fillWidth: true; spacing: 22
            ClippingRectangle {
                id: frame; implicitWidth: 168; implicitHeight: 168; radius: 84; color: Qt.alpha(Theme.ink, .06)
                Item {
                    id: stage; anchors.fill: parent; clip: true
                    property real zoom: 1
                    property real px: .5      // which part is seen, 0 to 1
                    property real py: .5
                    readonly property real k: photo.implicitWidth ? Math.max(width / photo.implicitWidth, height / photo.implicitHeight) * zoom : 1
                    function move(dx, dy) { const w = photo.width - width, h = photo.height - height; if (w > 0) px = Math.max(0, Math.min(1, px - dx / w)); if (h > 0) py = Math.max(0, Math.min(1, py - dy / h)) }
                    Image { id: photo; source: pg.fresh; asynchronous: true; cache: false; autoTransform: true; mipmap: true; sourceSize: Qt.size(1600, 1600); fillMode: Image.Stretch; width: implicitWidth * stage.k; height: implicitHeight * stage.k; x: (stage.width - width) * stage.px; y: (stage.height - height) * stage.py
                        onStatusChanged: if (status === Image.Error) { pg.fresh = ""; pg.error = "This picture cannot be read." } }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.OpenHandCursor; preventStealing: true; property real ox; property real oy
                    onPressed: e => { frame.forceActiveFocus(); ox = e.x; oy = e.y } onPositionChanged: e => { stage.move(e.x - ox, e.y - oy); ox = e.x; oy = e.y } onWheel: e => stage.zoom = Math.max(1, Math.min(4, stage.zoom * (e.angleDelta.y > 0 ? 1.1 : 1 / 1.1))) }
                Rectangle { anchors.fill: parent; radius: 84; color: "transparent"; border { width: frame.activeFocus ? 3 : 2; color: frame.activeFocus ? Theme.ink : Qt.alpha(Theme.accent, .6) } }
                activeFocusOnTab: true; Accessible.role: Accessible.Graphic; Accessible.name: T.tr("The part that is used, the arrow keys move it"); Accessible.focusable: true
                Keys.onLeftPressed: stage.move(8, 0); Keys.onRightPressed: stage.move(-8, 0); Keys.onUpPressed: stage.move(0, 8); Keys.onDownPressed: stage.move(0, -8)
            }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 12
                Text { text: T.tr("Size"); color: Theme.ink; font.pixelSize: 14 }
                SetSlide { name: T.tr("Size"); icon: "zoom-in-symbolic"; value: (stage.zoom - 1) / 3; onMoved: v => stage.zoom = 1 + v * 3 }
                Row { spacing: 6
                    SetPill { text: T.tr("Use this picture"); on: true; usable: photo.status === Image.Ready && !pg.help.working
                        onHit: stage.grabToImage(r => { const f = Quickshell.env("XDG_RUNTIME_DIR") + "/avela-face.png"; if (r.saveToFile(f)) { pg.act(["face", f]); pg.fresh = "" } else pg.error = "This picture cannot be read." }, Qt.size(512, 512)) }
                    SetPill { text: T.tr("Cancel"); onHit: pg.fresh = "" } }
            }
        }
    }
    SetCard {
        icon: "user-identity"; title: T.tr("Name"); sub: T.tr("Shown when you log in and on the lock screen")
        RowLayout {
            Layout.fillWidth: true; spacing: 8
            SetField { id: name; Layout.fillWidth: true; hint: T.tr("Your name"); input.maximumLength: 100; input.readOnly: !pg.d.service; onAccepted: if (save.usable) save.hit() }
            SetPill { id: save; text: T.tr("Save"); usable: pg.d.service && !pg.help.working && name.text.trim() !== "" && name.text.trim() !== pg.d.name; onHit: pg.act(["name", name.text]) }
        }
        SetNote { bad: false; visible: !pg.d.service; text: T.tr("To change the name, the service accountsservice must be installed.") }
        SetGet { visible: pg.ready && !pg.d.service; packages: "accountsservice"; onHere: pg.help.run(["info"]) }
    }
    SetCard {
        id: lock; icon: "preferences-desktop-user-password"; title: T.tr("Password"); sub: T.tr("For logging in and for the lock screen")
        readonly property bool same: fresh1.text === fresh2.text
        function send() {
            if (!go.usable) return
            if (!same) { pg.trouble = "The two new passwords are not the same."; fresh2.input.forceActiveFocus(); return }
            pg.trouble = ""; pg.changed = false; pg.help.run(["password"], old.text + "\n" + fresh1.text + "\n"); old.text = ""; fresh1.text = ""; fresh2.text = ""
        }
        component Secret: SetField { Layout.fillWidth: true; input.echoMode: TextInput.Password; input.inputMethodHints: Qt.ImhSensitiveData; input.maximumLength: 500; input.onTextEdited: { pg.trouble = ""; pg.changed = false } input.Keys.onEscapePressed: text = "" }
        Secret { id: old; hint: T.tr("Password now"); onAccepted: fresh1.input.forceActiveFocus() }
        GridLayout {
            Layout.fillWidth: true; columns: pg.wide < 560 ? 1 : 2; columnSpacing: 8; rowSpacing: 14; uniformCellWidths: true
            Secret { id: fresh1; hint: T.tr("New password"); onAccepted: fresh2.input.forceActiveFocus() }
            Secret { id: fresh2; hint: T.tr("New password again"); wrong: text !== "" && !fresh1.text.startsWith(text); onAccepted: lock.send() }
        }
        SetNote { text: T.tr(pg.trouble) }
        SetNote { bad: false; visible: pg.changed; text: T.tr("The password is changed.") + (pg.d.wallet ? " " + T.tr("Your wallet with saved passwords still has the old one. Change it there too, then it opens by itself when you log in.") : "") }
        SetPill { id: go; text: pg.help.now?.[0][0] === "password" ? T.tr("One moment") : T.tr("Change password"); usable: !pg.help.working && old.text !== "" && fresh1.text !== "" && fresh2.text !== ""; onHit: lock.send() }
    }
    SetCard {
        visible: pg.ready; icon: "preferences-desktop-locale"; title: T.tr("Language and formats"); sub: T.tr("Counts from the next time you log in")
        SetRow { text: T.tr("Like the computer"); on: pg.d.language === ""; onHit: pg.speak("") }
        Repeater { model: pg.d.languages; SetRow { required property var modelData; text: modelData[1]; note: pg.d.now === modelData[0] ? T.tr("in use now") : ""; on: pg.d.language === modelData[0]; onHit: pg.speak(modelData[0]) } }
        // not made ready on this computer yet: those Avela speaks are always on show
        Repeater { model: pg.d.more.filter(l => l[2] || tongues.all); SetRow { required property var modelData; text: modelData[1]; note: T.tr("not set up yet"); on: tongues.want === modelData[0]; onHit: { tongues.error = ""; tongues.want = on ? "" : modelData[0] } } }
        ColumnLayout {
            id: tongues; property bool all: false; property string want: ""; property string error: ""
            readonly property var admin: SetHelp.admin
            readonly property bool mine: admin.working && admin.now?.[0][0] === "language"
            Layout.fillWidth: true; spacing: 10; visible: pg.d.more.length > 0
            Connections { target: tongues.admin; function onSaid(args, d) { if (args[0] !== "language") return; tongues.error = d.error ?? ""; if (!d.error) { tongues.want = ""; pg.speak(args[1]) } } }
            SetNote { text: T.tr(tongues.error) }
            SetWait { visible: tongues.mine; step: tongues.admin.step; word: T.tr("This takes a few seconds") }
            SetWays {
                visible: tongues.want !== "" && !tongues.mine; usable: !tongues.admin.working; word: T.tr("Set it up and use it"); onDone: { tongues.error = ""; tongues.admin.run(["language", tongues.want]) }
                command: "echo '" + tongues.want + " UTF-8' | sudo tee -a /etc/locale.gen && sudo locale-gen"
                about: T.tr("The first part writes the language at the end of a list, with the rights of the administrator (sudo). locale-gen then makes everything on this list ready. Afterwards choose it above.")
            }
            SetPill { text: tongues.all ? T.tr("Fewer languages") : T.tr("More languages"); onHit: tongues.all = !tongues.all }
        }
        Text { Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("Avela itself speaks English, Danish and Turkish."); color: Theme.dim; font.pixelSize: 12 }
    }
    SetCard {
        SetLine { icon: "preferences-system-time"; text: T.tr("Date and time"); sub: T.tr("The time zone, and whether the clock sets itself"); SetPill { text: T.tr("More settings"); Accessible.name: text + ": " + T.tr("Date and time"); onHit: Quickshell.execDetached(["kcmshell6", "kcm_clock"]) } }
        SetLine { icon: "system-users"; text: T.tr("Other people on this computer"); sub: T.tr("Give everybody a login and a desktop of their own"); SetPill { text: T.tr("More settings"); Accessible.name: text + ": " + T.tr("Other people on this computer"); onHit: Quickshell.execDetached(["kcmshell6", "kcm_users"]) } }
    }
}
