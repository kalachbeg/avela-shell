import QtQuick
import Quickshell
import Quickshell.Io

// The held middle button scrolls, done by KWin itself. Programs that turn or move their picture with that button get it back while they are in front.
Scope {
    id: root
    readonly property var front: Windows.active
    readonly property bool needs: {
        const id = front?.appId ?? ""; if (!id) return false
        if (front.full || Game.on || Prefs.middleNot.includes(id)) return true
        if (/^(blender|unity|unreal|ue4|ue5|godot|gimp|krita|inkscape|freecad|steam_app_)|org\.(blender|godot|gimp|kde\.krita|inkscape|freecad)/i.test(id)) return true
        return ["3DGraphics", "2DGraphics", "RasterGraphics", "VectorGraphics", "Engineering", "Game"].some(c => (Windows.entry(id)?.categories ?? []).includes(c))
    }
    readonly property bool want: Prefs.middle && !needs
    property var told: null      // what KWin was asked for last. Nothing yet: who never turned it on is left alone, and after a restart it is asked anew
    onWantChanged: soon.restart()
    readonly property bool on: Prefs.middle
    onOnChanged: soon.restart()
    Timer { id: soon; interval: 120; onTriggered: if (set.running) restart(); else if (root.want !== root.told && (root.on || root.told !== null)) { root.told = root.want; set.exec(["python3", "-I", Prefs.folder + "/session/settings.py", "set", "middle", String(root.want)]) } }
    Process { id: set }
}
