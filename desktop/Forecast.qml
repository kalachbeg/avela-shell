pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The weather of the town the user picked. Asked for only while it is on show, in the popup or beside the clock.
Singleton {
    id: root
    property var st: ({ town: null, bar: false, problem: "", read: 0, now: null, hours: [], days: [] })
    readonly property var town: st.town
    readonly property bool bar: st.bar && !!town
    readonly property bool fits: !!st.now
    readonly property var here: Qt.locale()
    readonly property bool fahrenheit: here.measurementSystem === Locale.ImperialUSSystem
    readonly property bool open: Ui.popup === "history"
    property int eyes: 0            // so many widgets on the desktop show it
    readonly property bool shown: open || bar || eyes > 0
    property var towns: []          // the answer to a search
    property string problem: ""     // of the search: offline, service
    property string asked: ""       // the search that was answered
    onShownChanged: refresh()
    onOpenChanged: refresh()
    function refresh() { if (shown && town && !run.running) run.exec(cmd("refresh")) }
    function cmd(...a) { return ["python3", "-I", Prefs.folder + "/session/forecast.py", ...a] }

    function degrees(c) { return (Math.round(fahrenheit ? c * 1.8 + 32 : c) || 0) + "°" }
    function wind(ms) {
        const k = here.name.slice(0, 2)
        return fahrenheit || here.measurementSystem === Locale.ImperialUKSystem ? Math.round(ms * 2.237) + " mph" : ["da", "nb", "nn", "sv", "fi", "is"].includes(k) ? Math.round(ms) + " m/s" : Math.round(ms * 3.6) + " km/h" }
    function hour(h) { const n = Number(h.slice(0, 2)); return here.timeFormat(Locale.ShortFormat).toLowerCase().includes("ap") ? (n % 12 || 12) + " " + (n < 12 ? here.amText : here.pmText) : h.slice(0, 2) }
    function sign(code, day) {
        const by = day ? "" : "-night", part = day ? "-day" : "-night"
        const n = code === 0 ? "clear" + by : code === 1 ? "few-clouds" + by : code === 2 ? "clouds" + by : code === 3 ? "many-clouds" : code <= 48 ? "fog" : [56, 57, 66, 67].includes(code) ? "freezing-rain" : code <= 55 ? "showers-scattered" : code <= 65 ? "showers"
            : code <= 77 ? "snow" : code <= 82 ? "showers" + part : code <= 86 ? "snow-scattered" + part : code === 95 ? "storm" : "showers-scattered-storm"
        return "weather-" + n
    }
    function words(code) {
        return T.tr(code === 0 ? "Clear sky" : code === 1 ? "Mostly clear" : code === 2 ? "Partly cloudy" : code === 3 ? "Overcast" : code <= 48 ? "Fog" : [56, 57, 66, 67].includes(code) ? "Freezing rain" : code <= 55 ? "Drizzle" : code <= 65 ? "Rain" : code <= 77 ? "Snow" : code <= 82 ? "Showers" : code <= 86 ? "Snow showers" : "Thunderstorm") }

    // towns: only what was typed is sent, and one search at a time
    property string wish: ""
    function search(text) { wish = text.trim(); if (wish.length < 2) { towns = []; asked = ""; problem = "" } else if (!find.running) next() }
    function next() { find.what = wish; find.exec(cmd("search", wish)) }
    function choose(t) { towns = []; asked = wish = ""; change.exec(cmd("set", JSON.stringify(t))) }
    function forget() { change.exec(cmd("forget")) }
    function setBar(on) { change.exec(cmd("bar", on ? "on" : "off")) }

    function take(text) { try { st = JSON.parse(text) } catch (e) { console.warn("weather:", e) } }
    Process { id: run; running: true; command: root.cmd("get"); stdout: StdioCollector { onStreamFinished: root.take(text) } onExited: if (!root.once) { root.once = true; root.refresh() } }
    property bool once: false
    // the settings window and the calendar may both change the town
    FileView { path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/avela/forecast.json"; watchChanges: true; printErrors: false; onFileChanged: again.restart() }
    Timer { id: again; interval: 200; onTriggered: { if (run.running || change.running) restart(); else run.exec(root.cmd(root.shown ? "refresh" : "get")) } }
    Process { id: change; stdout: StdioCollector { onStreamFinished: { root.take(text); root.refresh() } } }
    Process { id: find; property string what; stdout: StdioCollector { onStreamFinished: { try { const r = JSON.parse(text); if (root.wish === find.what) { root.towns = r.towns; root.problem = r.problem ?? ""; root.asked = find.what } } catch (e) { console.warn("weather:", e) } } }
        onExited: if (root.wish.length >= 2 && root.wish !== what) Qt.callLater(root.next) }
    Timer { interval: 300000; repeat: true; running: root.shown && !!root.town; onTriggered: root.refresh() }      // the helper itself keeps to 30 minutes
}
