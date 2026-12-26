import QtQuick
import org.kde.kirigami as Kirigami

// How fast KDE wants things to move, 0 for not at all.
QtObject { readonly property real pace: Kirigami.Units.longDuration <= 1 ? 0 : Kirigami.Units.longDuration / 200 }
