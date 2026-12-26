import QtQuick
import org.kde.kscreenlocker as Locker

// Avela's face on KDE's lock screen: hands over what is typed and shows the answer. "authenticator", "config" and "kscreenlocker_..." come from KDE.
Item {
    id: lock
    Connections { target: root; function onClearPassword() { lock.empty() } }

    property string waiting: ""       // typed while the check still rests after a wrong try
    property bool awake: false        // the check runs only while somebody is here
    function wake() { if (!awake) { awake = true; authenticator.startAuthenticating() } rest.restart() }
    function empty() { waiting = ""; face.clear() }
    function answer(password) {
        if (face.open) { leave(); return }      // the check is done already, without a password
        wake(); face.wrong = false; face.message = ""; face.busy = true
        if (authenticator.inPasswordDelay) waiting = password; else authenticator.respond(password)
    }
    Component.onCompleted: wake()
    Binding { target: Theme.material; property: "kind"; value: config.avelaSurface || "glass" }
    Binding { target: Theme.material; property: "wish"; value: Number(config.avelaClear || .85) }
    Binding { target: Theme.material; property: "rough"; value: Number(config.avelaGrain || .5) }

    // the check is done: the face goes, then the screen opens. Locking waits for nothing.
    function leave() { if (out.running) return; face.enabled = false; face.shown = 0; if (Theme.go > 0) out.start(); else Qt.quit() }
    Timer { id: out; interval: Theme.go; onTriggered: Qt.quit() }

    Timer { id: rest; interval: 15000; onTriggered: { if (face.busy || face.typing) restart(); else { lock.awake = false; authenticator.stopAuthenticating() } } }
    Timer { interval: 1000; repeat: true; running: lock.awake && !authenticator.unlocked; onTriggered: authenticator.startAuthenticating() }      // it may have ended by itself
    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind !== 0) return      // a finger that was not known: the password still counts
            lock.empty(); face.busy = false; face.wrong = true
            authenticator.startAuthenticating()
        }
        function onSucceeded() {
            authenticator.stopAuthenticating()
            if (authenticator.hadPrompt) lock.leave()
            else { face.busy = false; face.open = true }      // nothing was asked: a passing hand must not open the screen
        }
        function onInfoMessageChanged() { if (authenticator.infoMessage) face.message = authenticator.infoMessage }
        function onErrorMessageChanged() { if (authenticator.errorMessage) face.message = authenticator.errorMessage }
        function onInPasswordDelayChanged() { if (!authenticator.inPasswordDelay && lock.waiting !== "") { const p = lock.waiting; lock.waiting = ""; authenticator.respond(p) } }
    }
    Loader { id: sleep; source: "Sleep.qml"; onLoaded: item.leaving.connect(root.clearPassword) }
    Loader { source: "Pace.qml"; onLoaded: Theme.pace = Qt.binding(() => item?.pace ?? 1) }
    Loader { id: keys; source: "KeyState.qml" }       // in parts of their own: without them the lock still works

    LockFace {
        id: face; anchors.fill: parent; here: monitor.active
        art: Qt.resolvedUrl("art").toString().replace("file://", "")
        picture: config.avelaPicture ? "file://" + config.avelaPicture.split("/").map(encodeURIComponent).join("/") : ""
        user: kscreenlocker_userName; fullName: config.avelaName ?? ""
        avatar: kscreenlocker_userImage ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
        sign: config.avelaSign || art.replace(/art$/, "sign.svg")
        caps: keys.item?.caps ?? false; layout: keys.item?.layout ?? ""
        onSubmit: password => lock.answer(password)
        onEdited: { lock.wake(); wrong = false; message = "" }
        onNextLayout: keys.item?.next()
    }
    HoverHandler { onPointChanged: lock.wake() }
    Locker.ActiveScreenMonitor { id: monitor; lockscreenState: Locker.LockscreenState; window: lock.Window.window; onActiveChanged: if (active) face.focusInput(); else lock.empty() }
}
