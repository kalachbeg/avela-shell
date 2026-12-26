import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The colours of the wallpaper, or one of your own, and how they are mixed. The desktop behind wears them at once.
ColumnLayout {
    spacing: 16
    Component.onCompleted: Colours.refresh()
    SetGround { Layout.fillWidth: true }
    SetMatch { Layout.fillWidth: true }
    SetColours { Layout.fillWidth: true; brief: true }
    SetSets { Layout.fillWidth: true; brief: true }
    Item { Layout.fillHeight: true }
}
