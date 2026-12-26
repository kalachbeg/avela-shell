import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Something this page needs is not there: a package, or a service that does not run. A button that gets it, and the command for the terminal.
ColumnLayout {
    id: get
    property string packages       // names with spaces between them, known to session/admin.py
    property string service        // or one of its services: cups, bluetooth, network
    property string unit           // what systemctl calls it
    property string error: ""
    signal here()                  // it is there now
    readonly property var admin: SetHelp.admin
    readonly property var work: service ? ["start", service] : ["install", ...packages.split(" ")]
    readonly property bool mine: admin.working && String(admin.now?.[0]) === String(work)
    Layout.fillWidth: true; spacing: 10
    Connections { target: get.admin; function onSaid(args, d) { if (get.visible && String(args) === String(get.work)) { get.error = d.error ?? ""; if (!d.error) get.here() } } }
    SetNote { text: T.tr(get.error) }
    SetWait { visible: get.mine; step: get.admin.step; word: get.service ? T.tr("This takes a few seconds") : T.tr("Installing. This can take a few minutes.") }
    SetWays {
        visible: !get.mine; usable: !get.admin.working; onDone: { get.error = ""; get.admin.run(get.work) }
        word: get.service ? T.tr("Start it now") : T.tr("Install it now"); command: get.service ? "sudo systemctl enable --now " + get.unit : "sudo pacman -Syu --needed " + get.packages
        about: get.service ? T.tr("sudo means: with the rights of the administrator. systemctl looks after the services. enable --now starts one now, and from now on with the computer.")
            : T.tr("sudo means: with the rights of the administrator. pacman looks after the programs of the system. -Syu brings everything up to date and installs what is named.")
    }
}
