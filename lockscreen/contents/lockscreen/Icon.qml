import QtQuick
import org.kde.kirigami as Kirigami

// The parts of desktop/Icon.qml that the lock screen needs.
Kirigami.Icon {
    property string name
    property int implicitSize: 16
    property bool dark: false
    implicitWidth: implicitSize; implicitHeight: implicitSize
    source: name
    isMask: /-symbolic$/.test(name); color: dark ? Theme.dark : Theme.ink
}
