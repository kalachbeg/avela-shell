import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// A greeting that goes softly from language to language, and below it the choice of your own: the whole shell speaks it from the next moment on.
ColumnLayout {
    id: f
    property var win: null
    readonly property string heading: ""
    property var d: null      // what the system has: the languages that are ready, and which one comes with the next login
    property string trouble: ""
    readonly property string next: (d?.language || d?.now || "").slice(0, 2)
    readonly property string own: d?.more.find(m => m[2] && m[0].startsWith(T.tongue()))?.[0] ?? ""      // could be made ready
    readonly property bool lacks: d !== null && Prefs.tongue !== "" && next !== T.tongue()
    readonly property bool setting: SetHelp.admin.working && SetHelp.admin.now?.[0][0] === "language"
    function ready(l) { const all = d.languages.map(x => x[0]).filter(x => x.startsWith(l)); return all.find(x => x === d.now) ?? all.find(x => /^(en_US|da_DK|tr_TR)\.UTF-8$/.test(x)) ?? all[0] }
    // the shell at once, and the programs from the next login on where the system knows the language; what was set before comes back with the first one
    function speak(l) {
        trouble = ""; Prefs.speak(l); show(l); if (!d || !win?.speech) return
        const s = win.speech, to = l === s.said ? undefined : ready(l)
        if (to) { s.moved = true; SetHelp.account.run(["language", to]) } else if (s.moved) { s.moved = false; SetHelp.account.run(["back", JSON.stringify(s.was)]) }
    }
    Component.onCompleted: { at = Math.max(0, words.findIndex(w => w[0] === T.tongue())); word.text = words[at][1]; SetHelp.account.run(["info"]) }
    Connections { target: SetHelp.account; function onSaid(args, d) { if (!d.languages) return; f.d = d; if (f.win && !f.win.speech) f.win.speech = { was: d.was, tongue: Prefs.language, said: T.tongue(), moved: false } } }
    Connections { target: SetHelp.admin; function onSaid(args, d) { if (args[0] !== "language") return; f.trouble = d.error ?? ""; if (!d.error && f.win?.speech) { f.win.speech.moved = true; SetHelp.account.run(["language", args[1]]) } } }
    spacing: 8

    // ---- the greeting: twice round, then it rests in your language; without animations it stands still
    readonly property var words: {
        const all = [["en", "Welcome"], ["tr", "Hoş geldiniz"], ["da", "Velkommen"], ["de", "Willkommen"], ["fr", "Bienvenue"], ["es", "Bienvenido"], ["it", "Benvenuti"], ["sv", "Välkommen"], ["pt", "Bem-vindo"], ["nl", "Welkom"], ["pl", "Witamy"]]
        if (Qt.fontFamilies().some(n => /(CJK|Sans|Serif|Gothic|Mincho).*\bJP\b|^(IPA|Takao|VL |M\+|M PLUS|Source Han)/.test(n))) all.splice(7, 0, ["ja", "ようこそ"])      // only with letters for it on this computer
        return all
    }
    property int at: 0
    property int turns: 0
    function show(l) { const i = words.findIndex(w => w[0] === l); turns = 2 * words.length; if (i >= 0 && i !== at) turn(i) }
    function turn(i) { at = i; change.restart() }
    Timer { interval: 3000; repeat: true; running: f.visible && f.enabled && Theme.settle > 0 && f.turns < 2 * f.words.length; onTriggered: { f.turns++; f.turn((f.at + 1) % f.words.length) } }
    SequentialAnimation {      // one word is gone before the next one comes
        id: change
        NumberAnimation { target: word; property: "opacity"; to: 0; duration: Theme.ms(420); easing.type: Easing.InOutSine }
        ScriptAction { script: { word.text = f.words[f.at][1]; word.anchors.verticalCenterOffset = Theme.settle > 0 ? 6 : 0 } }
        ParallelAnimation {
            NumberAnimation { target: word; property: "opacity"; to: 1; duration: Theme.ms(700); easing.type: Easing.InOutSine }
            Glide { target: word; property: "anchors.verticalCenterOffset"; to: 0; duration: Theme.ms(900) }
        }
    }
    Item {
        Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 100; Accessible.role: Accessible.Heading; Accessible.name: T.tr("Welcome")
        Text { id: word; anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter } color: Theme.ink; font { pixelSize: Math.min(68, f.width / 7.4); weight: Font.Light } textFormat: Text.PlainText; Accessible.ignored: true }
    }

    Text { Layout.fillWidth: true; Layout.bottomMargin: 6; horizontalAlignment: Text.AlignHCenter; text: T.tr("Choose your language"); color: Theme.ink; font.pixelSize: 20; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
    Repeater { model: T.tongues; SetRow { required property var modelData; implicitHeight: 46; text: modelData[1]; on: T.tongue() === modelData[0]; onHit: f.speak(modelData[0]) } }
    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: 6; Layout.preferredHeight: 52; spacing: 12
        Text {
            Layout.fillWidth: true; horizontalAlignment: get.visible ? Text.AlignLeft : Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.15; Accessible.role: Accessible.StaticText; Accessible.name: text
            text: f.setting ? T.tr("This takes a few seconds") : f.trouble ? T.tr(f.trouble) : f.lacks ? T.tr("Avela speaks it already. Other programs keep their language: this one is not set up on the computer yet.")
                : Prefs.tongue !== "" ? T.tr("Avela speaks it already. Other programs follow the next time you log in.") : T.tr("You can change it later in the settings.")
        }
        SetPill { id: get; visible: f.lacks && f.own !== "" && !Prefs.inWindow; usable: !SetHelp.admin.working; text: T.tr("Set it up"); onHit: { f.trouble = ""; SetHelp.admin.run(["language", f.own]) } }
    }
}
