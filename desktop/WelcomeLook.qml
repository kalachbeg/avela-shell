import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// How icons are drawn, and what bar, dock and menus are made of.
ColumnLayout {
    spacing: 22
    WelcomeIcons { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredHeight: 300; Layout.maximumHeight: 300; lines: 2; across: 4; size: 46 }
    SetLine {
        icon: "preferences-desktop-theme"; text: T.tr("Glass"); sub: T.tr("Bar, dock and menus let the wallpaper shine through, softly blurred.")
        SetSwitch { name: T.tr("Glass"); on: Prefs.surface !== "plain"; onHit: Prefs.setAll(on ? { pane: Prefs.surface, surface: "plain" } : { surface: Prefs.pane }) }
    }
    Item { Layout.fillHeight: true }
}
