import QtQuick
import QtQuick.Layouts
// The name of a page and what is on it.
RowLayout {
    property var page: null      // [name, icon, text, sub, ...]
    Layout.fillWidth: true; Layout.bottomMargin: 6; spacing: 14
    Icon { implicitSize: 44; name: !parent.page ? "" : parent.page[0] === "command" ? parent.page[1] : "preferences-avela-" + parent.page[0]; fallback: parent.page?.[1] ?? "application-x-executable" }
    Column {
        Layout.fillWidth: true; spacing: 1
        Text { width: parent.width; text: parent.parent.page?.[2] ?? ""; color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold; elide: Text.ElideRight; Accessible.role: Accessible.Heading; Accessible.name: text }
        Text { width: parent.width; text: parent.parent.page?.[3] ?? ""; color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
    }
}
