import QtQuick
import org.kde.plasma.private.sessions

// Tells when the computer goes to sleep, so that nothing half typed waits on the screen afterwards.
Item {
    signal leaving()
    SessionManagement { id: session }
    Connections { target: session; function onAboutToSuspend() { leaving() } }
}
