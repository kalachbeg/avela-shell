import QtQuick
import org.kde.kirigami as Kirigami

// The parts of desktop/Icon.qml that the lock screen needs.
Kirigami.Icon {
    property string name
    property int implicitSize: 16
    property bool dark: false
    implicitWidth: implicitSize; implicitHeight: implicitSize
    source: name; roundToIconSize: name[0] !== "/"      // the sign is drawn for exactly its size, KDE would make 22 out of 30
    isMask: /-symbolic$/.test(name); color: dark ? Theme.dark : Theme.ink
}
