import QtQuick
import Quickshell
import "I18n.js" as T

// Plasma's own shortcuts that this shell answers, with the keys the user has for them. In a Plasma session they go to Plasma as always.
Scope {
    Hotkey { owner: "plasmashell"; name: "activate application launcher"; text: T.tr("Programs"); keys: ["Meta", "Alt+F1"]; onHit: Ui.toggle("launchpad", Windows.screen) }
    Hotkey { owner: "plasmashell"; name: "toggle do not disturb"; text: T.tr("Do not disturb"); onHit: Prefs.set("quiet", !Prefs.quiet) }
    Connections { target: Hotkeys; function onAsked(what, a) {
        if (what === "activateLauncherMenu") Ui.toggle("launchpad", Windows.screen)
        else if (what === "setWallpaper" && /^file:\/\//.test(a[1].Image ?? "")) Prefs.set("wallpaper", decodeURIComponent(a[1].Image.slice(7)))      // "use as wallpaper" in the file manager
    } }
}
