import QtQuick
import QtQuick.Effects
import "I18n.js" as T

// The face of the lock screen and of the login screen. It only shows and reports; whoever uses it checks the password.
// Somebody is here: picture, name and password field. Nobody is: only the clock and the wallpaper. The first key brings the field and is typed into it.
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
    property var people: []         // names of the users to choose from
    property int person: 0
    property bool busy: false
    property bool wrong: false
    property string message
    property bool login: false
    property var sessions: []
    property int session: 0
    property bool here: true        // the screen that is typed on; the others show only the clock
    property bool awake: login      // after switching on somebody sits there, after locking nobody
    property bool open: false       // no password is asked for: Enter is enough
    signal submit(string password)
    signal arrived()        // the pointer came to this screen, while another one is typed on
    signal edited()
    signal power(string what)
    signal nextLayout()
    signal pickUser(int index)
    signal pickSession(int index)
    function clear() { field.text = ""; plain = false }
    function focusInput() { field.forceActiveFocus() }
    function wake() { awake = true; nap.restart() }

    property string sure: ""      // power button that waits for a second click
    property Item told: null      // the button under the pointer, whose name appears after a moment
    property bool plain: false    // the password can be read
    property bool hint: false     // Enter without a password
    property int misses: 0        // wrong ones in a row
    property bool leaving: false
    property real shown: 0
    property real there: awake && here ? 1 : 0
    property real veil: .5        // how much the picture is darkened
    readonly property string said: message !== "" ? message : wrong ? T.tr("That password is not right. Try again.") : hint ? T.tr("Type your password") : ""
    readonly property string advice: wrong && message === "" && misses > 1 && layout !== "" ? T.tr("The keyboard is set to %1").replace("%1", layout) : ""      // the usual reason when it goes wrong again and again
    readonly property bool typing: field.text !== ""
    readonly property string mood: busy ? "busy" : wrong ? "hot" : "calm"
    readonly property color bad: "#ffa396"
    readonly property color ground: Qt.alpha(Theme.base, Math.min(.88, .34 + veil * .8))      // under what is typed or pressed: the brighter the picture, the more solid
    readonly property string name: fullName || user
    // Enter in an empty field is mostly a slip, and a few wrong tries lock a user out for minutes. Pressed again it asks the login whether this user has a password at all.
    function send() { if (busy) return; if (typing || open || hint && login) { hint = false; submit(field.text) } else { edited(); hint = true } }
    // sizes follow the screen, but not all the way
    readonly property real k: { const n = Math.min(width / 1920, height / 1080); return Math.max(.8, Math.min(1.8, 1 + (n - 1) * .7)) }
    function px(n) { return Math.round(n * k) }
    onWrongChanged: if (wrong) { misses++; wake(); shake.restart(); focusInput() }
    onMessageChanged: if (message !== "") wake()
    onOpenChanged: if (open) wake()
    onBusyChanged: if (busy) plain = false
    onUserChanged: misses = 0
    onLeavingChanged: shown = leaving ? 0 : 1
    onSureChanged: if (sure) calm.restart()
    onHereChanged: { clear(); hint = false; sure = ""; users.on = false; desks.on = false; focusInput() }
    onAwakeChanged: if (!awake) { clear(); hint = false; sure = ""; users.on = false; desks.on = false; focusInput() }
    onSaidChanged: if (said && here) note.Accessible.announce(said + " " + advice, Accessible.Assertive)
    onCapsChanged: if (caps && awake && here) note.Accessible.announce(T.tr("Caps Lock is on"), Accessible.Assertive)
    Component.onCompleted: { shown = 1; focusInput() }
    Appear on shown {}
    Behavior on there { Glide { duration: Theme.come } }
    Behavior on veil { Glide {} }
    Timer { id: slowly; interval: 600 }
    Timer { id: calm; interval: 5000; onTriggered: face.sure = "" }
    Timer { id: nap; interval: face.login ? 60000 : 30000; running: face.awake; onTriggered: if (face.busy || face.typing || face.open || users.on || desks.on) restart(); else face.awake = false }
    Timer { id: clock; property date date: new Date(); interval: 1000; repeat: true; running: true; onTriggered: { const now = new Date(); if (now.getMinutes() !== date.getMinutes() || now - date > 60000) date = now } }

    component Ring: Rectangle { anchors.fill: parent; anchors.margins: -3; radius: height / 2; color: "transparent"; border { width: 1; color: Qt.alpha(Theme.accent, .8) } visible: parent.activeFocus }
    component Press: Rectangle {     // what can be pressed, with the pointer or the keyboard
        id: press
        property string tip
        property string label: tip
        property bool armed: false
        property real rest: .12     // how much of a ground it has by itself
        readonly property bool near: area.containsMouse
        signal hit()
        height: face.px(36); width: height; radius: height / 2
        color: armed ? Theme.solid : Qt.alpha(Theme.ink, near ? Math.max(.16, rest + .08) : rest)
        activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: label; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit(); Keys.onSpacePressed: hit()
        Behavior on color { Tint {} }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: press.hit() }
        onNearChanged: if (near) { face.told = press; slowly.restart() } else if (face.told === press) face.told = null
        Ring {}
    }
    component Choice: Glass {       // a short list to pick from; arrows, Enter and Escape work
        id: list
        property var rows: []
        property int current: 0
        property bool on: false
        property real up: on ? 1 : 0
        signal picked(int index)
        function toggle() { if (on) close(); else { on = true; view.currentIndex = current; view.forceActiveFocus() } }
        function close() { on = false; face.focusInput() }
        function pick(i) { close(); if (i !== current) picked(i) }
        z: 5; backdrop: soft; tint: Qt.alpha(Theme.base, Math.max(.84, face.ground.a)); width: face.px(250); height: view.height + 12
        visible: up > 0; opacity: up; scale: .97 + .03 * up
        Appear on up {}
        ListView {
            id: view; anchors { left: parent.left; right: parent.right; margins: 6; verticalCenter: parent.verticalCenter }
            height: Math.min(count, 6) * face.px(40); clip: true; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: 0; model: list.rows; Accessible.role: Accessible.List
            Keys.onEscapePressed: list.close(); Keys.onTabPressed: list.close(); Keys.onBacktabPressed: list.close()
            Keys.onReturnPressed: list.pick(currentIndex); Keys.onEnterPressed: list.pick(currentIndex); Keys.onSpacePressed: list.pick(currentIndex)
            delegate: Rectangle {
                id: line
                required property int index
                required property string modelData
                width: ListView.view.width; height: face.px(40); radius: 9; color: ListView.isCurrentItem ? Qt.alpha(Theme.ink, .12) : "transparent"; focus: true
                Accessible.role: Accessible.ListItem; Accessible.name: modelData; Accessible.selected: index === list.current; Accessible.focusable: true; Accessible.onPressAction: list.pick(index)
                Text { anchors { left: parent.left; leftMargin: face.px(14); right: tick.left; rightMargin: 8; verticalCenter: parent.verticalCenter } text: line.modelData; color: Theme.ink; font.pixelSize: face.px(14); elide: Text.ElideRight; textFormat: Text.PlainText }
                Icon { id: tick; anchors { right: parent.right; rightMargin: face.px(12); verticalCenter: parent.verticalCenter } implicitSize: face.px(16); name: "object-select-symbolic"; visible: line.index === list.current }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: view.currentIndex = line.index; onClicked: list.pick(line.index) }
            }
        }
    }

    Rectangle { anchors.fill: parent; color: Theme.base }
    Item {      // the picture, blurred at a low resolution and stretched: the same softness on every screen
        id: soft; anchors.fill: parent; opacity: face.login ? face.shown : 1
        Item {
            readonly property real k: Math.max(1, face.height / 300)
            width: Math.ceil(face.width / k); height: Math.ceil(face.height / k); scale: k; transformOrigin: Item.TopLeft
            Image { id: pic; anchors.fill: parent; visible: false; property bool lost: false      // no picture, or one that cannot be read: the night forest
                readonly property string forest: face.art ? "file://" + face.art + "/wallpapers/avela-night-forest.jpg" : ""
                source: forest && (lost || face.picture.toString() === "") ? forest : face.picture; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(width * 2, height * 2); mipmap: true; onStatusChanged: { if (status === Image.Error) Qt.callLater(() => lost = true); probe.requestPaint() } }
            MultiEffect { anchors.fill: parent; visible: pic.status === Image.Ready; source: pic; blurEnabled: true; blur: .6 + .4 * face.there; blurMax: 28; saturation: .2; autoPaddingEnabled: false }
        }
    }
    // the lock screen comes out of the clear wallpaper of the desktop and goes back into it
    Image { anchors.fill: parent; visible: opacity > 0; opacity: 1 - face.shown; source: face.login || pic.lost ? "" : face.picture; asynchronous: true; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(face.width, face.height) }
    Rectangle {     // darker, most at the edges, so that light text can be read on any picture
        id: shade; anchors.fill: parent; opacity: face.shown
        readonly property real a: face.veil
        gradient: Gradient { GradientStop { position: 0; color: Qt.alpha("#161514", shade.a + .03) } GradientStop { position: .5; color: Qt.alpha("#161514", shade.a) } GradientStop { position: 1; color: Qt.alpha("#161514", shade.a + .08) } }
    }
    Canvas {        // the brightest part decides how dark it has to be: there too the text needs 4.5 to 1. Parts, not points: a small light is gone in the blur
        id: probe; width: 96; height: 54; opacity: 0
        property int tries: 0
        Timer { id: again; interval: 150; onTriggered: probe.requestPaint() }
        function light(c) { const f = v => v <= .04 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4); return .2126 * f(c[0]) + .7152 * f(c[1]) + .0722 * f(c[2]) }
        onPaint: {
            if (pic.status !== Image.Ready) return
            const c = getContext("2d"); c.clearRect(0, 0, 96, 54); c.drawImage(pic, 0, 0, 96, 54)
            const d = c.getImageData(0, 0, 96, 54).data; let top = null
            if (d[3] < 250) { if (tries++ < 12) again.start(); return }      // not drawn yet; until then the middle value stays
            for (let y = 0; y < 54; y += 9) for (let x = 0; x < 96; x += 8) {
                const sum = [0, 0, 0]
                for (let n = 0; n < 72; n++) for (let i = 0; i < 3; i++) sum[i] += d[((y + Math.floor(n / 8)) * 96 + x + n % 8) * 4 + i] / 255 / 72
                if (!top || light(sum) > light(top)) top = sum
            }
            const ink = light([Theme.ink.r, Theme.ink.g, Theme.ink.b]); let a = .16
            while (a < .8 && (ink + .05) / (light(top.map((v, i) => v * (1 - a) + [.086, .082, .078][i] * a)) + .05) < 5.4) a += .02
            face.veil = a
        }
    }
    Image { anchors.fill: parent; source: "assets/grain.png"; fillMode: Image.Tile; smooth: false }      // fine grain against stripes in the soft colours
    MouseArea {
        anchors.fill: parent; hoverEnabled: true; cursorShape: face.awake ? Qt.ArrowCursor : Qt.BlankCursor
        property point from: Qt.point(-1, -1)      // a mouse that only trembles wakes nobody
        onPositionChanged: mouse => { if (face.awake && face.here) nap.restart(); else if (from.x < 0) from = Qt.point(mouse.x, mouse.y); else if (Math.abs(mouse.x - from.x) + Math.abs(mouse.y - from.y) > 30) { from = Qt.point(-1, -1); if (face.here) face.wake(); else face.arrived() } }
        onClicked: { face.sure = ""; users.on = false; desks.on = false; if (!face.here) face.arrived(); face.wake(); face.focusInput() }
    }

    Column {        // in the upper half; higher and smaller when the field needs the place
        id: time
        readonly property real small: 1 - .32 * face.there
        readonly property real low: face.height * .39 - height / 2
        readonly property real high: Math.max(face.px(16), (card.place - height * .68) * .52)
        x: (face.width - width) / 2; y: low + (high - low) * face.there - (1 - face.shown) * 14; scale: small; transformOrigin: Item.Top
        opacity: face.shown * (card.place > height * .72 ? 1 : 1 - face.there)
        layer.enabled: true; layer.smooth: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: .35; shadowBlur: .8; shadowVerticalOffset: 2; blurMax: 32 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font { pixelSize: face.px(164); weight: Font.Medium; letterSpacing: -face.px(3) } lineHeight: .92; renderType: Text.CurveRendering; Accessible.role: Accessible.StaticText; Accessible.name: text }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(clock.date, "dddd d. MMMM"); color: Theme.ink; font { pixelSize: face.px(27); weight: Font.Medium } renderType: Text.CurveRendering; Accessible.role: Accessible.StaticText; Accessible.name: text }
    }

    Item {
        id: card
        readonly property real place: Math.round(face.height * .59 - height / 2)
        width: face.px(340); height: pill.y + pill.height; x: (face.width - width) / 2; y: place + (1 - face.there) * face.px(28)
        opacity: face.shown * face.there; enabled: face.here
        transform: Translate { id: push }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: push; property: "x"; to: -9; duration: Theme.ms(60); easing.type: Easing.OutCubic }
            NumberAnimation { target: push; property: "x"; to: 7; duration: Theme.ms(90); easing.type: Easing.InOutSine }
            NumberAnimation { target: push; property: "x"; to: -4; duration: Theme.ms(80); easing.type: Easing.InOutSine }
            NumberAnimation { target: push; property: "x"; to: 0; duration: Theme.ms(110); easing.type: Easing.OutCubic }
        }

        RectangularShadow { anchors.fill: head; radius: head.radius; blur: 40; offset.y: 8; color: "#55000000" }
        Rectangle {     // the picture of the user, else Avela's own face, else the first letter
            id: head; anchors.horizontalCenter: parent.horizontalCenter; width: face.px(124); height: width; radius: width / 2; color: own.shown ? Qt.tint(Theme.base, Qt.alpha(Theme.accent, .2)) : Theme.solid
            Text { anchors.centerIn: parent; visible: photo.status !== Image.Ready && !own.shown; text: face.name.charAt(0).toUpperCase(); color: Theme.dark; font.pixelSize: face.px(50); font.weight: Font.DemiBold }
            Image { id: photo; anchors.fill: parent; visible: false; source: face.avatar === "" ? "" : face.avatar[0] === "/" ? "file://" + face.avatar : face.avatar; sourceSize: Qt.size(256, 256); fillMode: Image.PreserveAspectCrop; mipmap: true; layer.enabled: true }
            Rectangle { id: round; anchors.fill: parent; radius: head.radius; visible: false; layer.enabled: true }
            MultiEffect { anchors.fill: parent; visible: photo.status === Image.Ready; source: photo; maskEnabled: true; maskSource: round; maskThresholdMin: .5; maskSpreadAtMin: 1 }
            Item {     // calm; busy while the password is checked; not amused by a wrong one
                id: own; anchors.fill: parent
                layer.enabled: shown; layer.smooth: true; layer.textureSize: Qt.size(width * 2, height * 2)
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
                        Behavior on opacity { NumberAnimation { duration: Theme.ms(350); easing.type: Easing.InOutSine } }
                    }
                }
            }
            Rectangle { anchors.fill: parent; radius: head.radius; color: "transparent"; border { width: 1; color: Qt.alpha(Theme.ink, .3) } }
        }
        Text {
            id: who; anchors { top: head.bottom; topMargin: face.px(18); horizontalCenter: parent.horizontalCenter } width: Math.min(implicitWidth, parent.width - face.px(60))
            text: face.name; color: Theme.ink; font { pixelSize: face.px(24); weight: Font.DemiBold } elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.StaticText; Accessible.name: text
        }
        Press {     // several users: the name opens the list
            id: swap; visible: face.people.length > 1 && !face.busy; rest: users.on ? .12 : 0; height: face.px(40); width: who.width + face.px(56); x: who.x - face.px(17); anchors.verticalCenter: who.verticalCenter
            tip: users.on ? "" : T.tr("Another user"); label: T.tr("Another user") + ": " + face.name; Keys.onDownPressed: hit(); onHit: users.toggle()
            Icon { anchors { right: parent.right; rightMargin: face.px(14); verticalCenter: parent.verticalCenter } implicitSize: face.px(16); name: "go-down-symbolic"; opacity: .75 }
        }

        Glass {
            id: pill; anchors { left: parent.left; right: parent.right; top: who.bottom; topMargin: face.px(22) } height: face.px(52); radius: height / 2
            backdrop: soft; tint: face.ground
            Rectangle { anchors.fill: parent; radius: pill.radius; color: Qt.alpha(Theme.ink, .08); border { width: 1; color: face.wrong ? face.bad : Qt.alpha(Theme.accent, field.activeFocus ? .65 : 0); Behavior on color { Tint {} } } }
            TextInput {
                id: field; anchors { left: parent.left; leftMargin: face.px(22); right: signs.left; rightMargin: face.px(8); top: parent.top; bottom: parent.bottom } verticalAlignment: TextInput.AlignVCenter
                echoMode: face.plain ? TextInput.Normal : TextInput.Password; passwordCharacter: "●"; passwordMaskDelay: 0; color: Theme.ink; font { pixelSize: face.px(face.plain || !text ? 17 : 14); letterSpacing: text && !face.plain ? face.px(3) : 0 } clip: true; focus: true
                readOnly: face.busy; opacity: face.busy ? .5 : 1; selectByMouse: true; selectionColor: Theme.accent; selectedTextColor: Theme.dark
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase; activeFocusOnTab: true
                cursorDelegate: Rectangle { width: 2; radius: 1; color: Theme.accent; visible: field.cursorVisible && face.awake && !face.busy }
                Accessible.role: Accessible.EditableText; Accessible.name: T.tr("Password"); Accessible.description: T.tr("Password") + ": " + face.name; Accessible.passwordEdit: true
                onTextEdited: { face.hint = false; face.wake(); face.edited() }
                onAccepted: face.send()
                Keys.priority: Keys.BeforeItem
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) { face.sure = ""; if (text) { face.clear(); face.edited() } else if (face.awake && !face.open) face.awake = false; return }
                    if (face.awake) { nap.restart(); return }
                    face.wake()      // whoever wakes the screen with Space, Enter or an arrow does not mean to type it
                    event.accepted = [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter, Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_Backspace, Qt.Key_Delete, Qt.Key_Up, Qt.Key_Down, Qt.Key_Left, Qt.Key_Right].includes(event.key)
                }
                Behavior on opacity { Glide { duration: Theme.quick } }
                Text { x: 3; anchors.verticalCenter: parent.verticalCenter; visible: !field.text; text: face.open ? T.tr("Unlock") : T.tr("Password"); color: Theme.dim; font.pixelSize: face.px(17) }
            }
            Row {
                id: signs; anchors { right: go.left; rightMargin: face.px(4); verticalCenter: parent.verticalCenter }
                Press {     // a password typed in the wrong keyboard layout never fits
                    visible: face.layout !== ""; rest: 0; height: face.px(34); width: Math.max(height, abc.implicitWidth + face.px(18))
                    tip: T.tr("Keyboard layout"); label: tip + ": " + face.layout; onHit: { face.nextLayout(); face.focusInput() }
                    Text { id: abc; anchors.centerIn: parent; text: face.layout.slice(0, 4); color: face.advice ? face.bad : Theme.dim; font { pixelSize: face.px(13); weight: Font.DemiBold } textFormat: Text.PlainText }
                }
                Press {
                    visible: face.typing && !face.busy; rest: 0; height: face.px(34); tip: face.plain ? T.tr("Hide the password") : T.tr("Show the password"); onHit: { face.plain = !face.plain; face.focusInput() }
                    Icon { anchors.centerIn: parent; implicitSize: face.px(18); name: face.plain ? "view-hidden-symbolic" : "view-visible-symbolic" }
                }
            }
            Press {
                id: go; anchors { right: parent.right; rightMargin: face.px(5); verticalCenter: parent.verticalCenter } height: face.px(42); visible: !face.busy
                tip: face.login ? T.tr("Log in") : T.tr("Unlock"); armed: face.typing || face.open; onHit: { face.send(); face.focusInput() }
                Icon { anchors.centerIn: parent; implicitSize: face.px(20); name: "go-next-symbolic"; dark: go.armed }
            }
            Item {      // waiting for the answer
                anchors.centerIn: go; width: face.px(24); height: width; visible: face.busy
                Accessible.role: Accessible.ProgressBar; Accessible.name: T.tr("Checking")
                Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border { width: 2; color: Qt.alpha(Theme.ink, .16) } }
                Item {
                    anchors.fill: parent
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: -1; width: 4; height: 4; radius: 2; color: Theme.accent }
                    RotationAnimator on rotation { running: face.busy; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                }
            }
        }
        Column {
            id: note; anchors { top: pill.bottom; topMargin: face.px(16); horizontalCenter: parent.horizontalCenter } width: face.px(520); spacing: face.px(8)
            Accessible.role: Accessible.AlertMessage; Accessible.name: face.said + " " + face.advice
            Text { width: parent.width; visible: text !== ""; horizontalAlignment: Text.AlignHCenter; text: face.said; color: Theme.ink; font { pixelSize: face.px(15); weight: Font.Medium } wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; visible: text !== ""; horizontalAlignment: Text.AlignHCenter; text: face.advice; color: Theme.ink; font.pixelSize: face.px(14); wrapMode: Text.Wrap; textFormat: Text.PlainText }
            Row {
                visible: face.caps; anchors.horizontalCenter: parent.horizontalCenter; spacing: face.px(7)
                Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: face.px(16); name: "input-caps-on-symbolic" }
                Text { text: T.tr("Caps Lock is on"); color: Theme.ink; font { pixelSize: face.px(15); weight: Font.Medium } Accessible.role: Accessible.StaticText; Accessible.name: text }
            }
        }
        Choice { id: users; anchors { top: swap.bottom; topMargin: 6; horizontalCenter: parent.horizontalCenter } transformOrigin: Item.Top; rows: face.people; current: face.person; onPicked: i => face.pickUser(i) }
    }

    Icon { visible: face.sign !== ""; opacity: .8 * face.shown; implicitSize: face.px(28); name: face.sign; anchors { left: parent.left; bottom: parent.bottom; margins: face.px(40) } }
    // only on the login screen: which desktop to start, and the power buttons
    Glass {
        id: bar
        backdrop: soft; visible: face.login && opacity > 0; enabled: face.here; opacity: face.shown * face.there; radius: height / 2; width: row.width + face.px(16); height: face.px(52); tint: face.ground
        anchors { right: parent.right; bottom: parent.bottom; margins: face.px(28) }
        Row {
            id: row; anchors.centerIn: parent; spacing: face.px(6)
            Press {
                visible: face.sessions.length > 1; rest: desks.on ? .16 : 0; width: desk.width + face.px(46)
                tip: desks.on ? "" : T.tr("Desktop to start"); label: T.tr("Desktop to start") + ": " + desk.text; Keys.onUpPressed: hit(); onHit: desks.toggle()
                Text { id: desk; x: face.px(16); anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, face.px(200)); elide: Text.ElideRight; text: face.sessions[face.session] ?? ""; color: Theme.ink; font { pixelSize: face.px(14); weight: Font.Medium } textFormat: Text.PlainText }
                Icon { anchors { right: parent.right; rightMargin: face.px(12); verticalCenter: parent.verticalCenter } implicitSize: face.px(14); name: "go-up-symbolic"; opacity: .75 }
            }
            Repeater {      // the first click asks, the second one does it
                model: [["system-suspend-symbolic", T.tr("Sleep"), "suspend"], ["system-reboot-symbolic", T.tr("Restart"), "reboot"], ["system-shutdown-symbolic", T.tr("Shut down"), "poweroff"]]
                Press {
                    id: key
                    required property var modelData
                    armed: face.sure === modelData[2]; tip: armed ? "" : modelData[1]; label: modelData[1] + (armed ? "?" : ""); width: armed ? ask.implicitWidth + face.px(56) : height; clip: width !== height
                    onHit: { if (armed) { face.sure = ""; face.power(modelData[2]) } else { face.sure = modelData[2]; nap.restart(); note.Accessible.announce(key.label, Accessible.Assertive) } }
                    Keys.onEscapePressed: { face.sure = ""; face.focusInput() }
                    Behavior on width { Glide {} }
                    Icon { x: face.px(9); anchors.verticalCenter: parent.verticalCenter; implicitSize: face.px(18); name: key.modelData[0]; dark: key.armed }
                    Text { id: ask; x: face.px(38); anchors.verticalCenter: parent.verticalCenter; opacity: key.armed ? 1 : 0; text: key.modelData[1] + "?"; color: Theme.dark; font { pixelSize: face.px(14); weight: Font.DemiBold } Behavior on opacity { Glide {} } }
                }
            }
        }
    }
    Choice { id: desks; anchors { right: bar.right; bottom: bar.top; bottomMargin: 10 } transformOrigin: Item.BottomRight; rows: face.sessions; current: face.session; onPicked: i => face.pickSession(i) }
    Rectangle {
        id: tag; readonly property bool on: face.told !== null && face.told.tip !== "" && !slowly.running
        property string words
        onOnChanged: if (on) { words = face.told.tip; const p = face.told.mapToItem(face, face.told.width / 2, 0); x = Math.max(8, Math.min(face.width - width - 8, p.x - width / 2)); y = p.y - height - 8 }
        z: 9; width: spoken.implicitWidth + face.px(22); height: spoken.implicitHeight + face.px(12); radius: 8; color: Qt.alpha(Theme.base, .94); border { width: 1; color: Qt.alpha(Theme.ink, .13) }
        opacity: on ? 1 : 0; visible: opacity > 0
        Behavior on opacity { Glide { duration: Theme.quick } }
        Text { id: spoken; anchors.centerIn: parent; text: tag.words; color: Theme.ink; font.pixelSize: face.px(13); textFormat: Text.PlainText }
    }
}
