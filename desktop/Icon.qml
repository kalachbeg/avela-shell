import QtQuick
import Quickshell
import Quickshell.Widgets

// An icon by name, by path, or a fallback when the theme does not know it.
IconImage {
    property string name
    property string fallback: "application-x-executable"
    source: name === "" ? Quickshell.iconPath(fallback) : /^(\/|file:|image:)/.test(name) ? (name[0] === "/" ? "file://" + name : name) : Quickshell.iconPath(name, fallback)
    asynchronous: true
}
