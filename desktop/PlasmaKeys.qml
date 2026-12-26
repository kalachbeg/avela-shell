import QtQuick
import Quickshell
import "I18n.js" as T

// Plasma's own shortcuts that this shell answers, with the keys the user has for them. In a Plasma session they go to Plasma as always.
Scope {
    Hotkey { owner: "plasmashell"; name: "activate application launcher"; text: T.tr("Programs"); keys: ["Meta", "Alt+F1"]; onHit: Ui.toggle("launchpad", Windows.screen) }
    Hotkey { name: "system panel"; text: T.tr("System panel"); keys: ["Meta+Tab"]; onHit: Ui.toggle("system", Windows.screen) }      // where KWin has Meta+Tab for its windows it stays there until you choose
    // the keys people know from Windows
    Hotkey { name: "settings"; text: T.tr("Settings"); keys: ["Meta+I"]; from: "systemsettings.desktop"; onHit: { Ui.close(); Quickshell.execDetached([Prefs.folder + "/bin/avela", "settings"]) } }
    Hotkey { name: "control panel"; text: T.tr("Control panel"); keys: ["Meta+A"]; onHit: Ui.toggle("control", Windows.screen) }
    Hotkey { name: "messages"; text: T.tr("Calendar and messages"); keys: ["Meta+N"]; onHit: Ui.toggle("history", Windows.screen) }
    Hotkey { name: "search"; text: T.tr("Search"); keys: ["Meta+S"]; onHit: Ui.toggle("launchpad", Windows.screen) }
    Hotkey { name: "run"; text: T.tr("Search and start"); keys: ["Meta+R"]; from: "org.kde.spectacle.desktop/RecordRegion"; onHit: Ui.toggle("launchpad", Windows.screen) }      // recording keeps Meta+Shift+R
    Hotkey { name: "task manager"; text: T.tr("What the computer is doing"); keys: ["Ctrl+Shift+Escape"]; onHit: Ui.toggle("system", Windows.screen) }
    Hotkey { owner: "plasmashell"; name: "toggle do not disturb"; text: T.tr("Do not disturb"); onHit: Prefs.set("quiet", !Prefs.quiet) }
    Connections { target: Hotkeys; function onAsked(what, a) {
        if (what === "activateLauncherMenu") Ui.toggle("launchpad", Windows.screen)
        else if (what === "setWallpaper" && /^file:\/\//.test(a[1].Image ?? "")) Prefs.set("wallpaper", decodeURIComponent(a[1].Image.slice(7)))      // "use as wallpaper" in the file manager
    } }
}
