pragma Singleton
import QtQuick
import Quickshell

// The notifications of this session, newest first. Kept in memory only.
Singleton {
    id: root
    property var list: []       // { key, app, icon, title, text, time }
    property int last: 0
    // some programs write tags although we do not ask for them
    function plain(s) { return s.replace(/<br\s*\/?>/gi, "\n").replace(/<\/?(b|i|u|a|p|em|strong|span|font|tt|img|html|body|qt)(\s[^>]*)?>/gi, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&(apos|#39);/g, "'").replace(/&amp;/g, "&") }
    function add(n) {
        if (n.transient) return
        const key = ++last, time = new Date()
        // the sender may change the text later, and its picture is gone when the message closes
        const copy = () => ({ key: key, time: time, app: n.appName, title: plain(n.summary.slice(0, 300)), text: plain(n.body.slice(0, 4000)),
            icon: /^(\/|file:|image:\/\/icon\/)/.test(n.image) ? n.image : n.appIcon || DesktopEntries.heuristicLookup(n.desktopEntry || n.appName)?.icon || "" })
        const change = () => { if (list.some(e => e.key === key)) list = list.map(e => e.key === key ? copy() : e) }
        list = [copy(), ...list].slice(0, 100)
        n.summaryChanged.connect(change); n.bodyChanged.connect(change)
    }
    // a word of the shell itself
    function note(app, icon, title, text) { list = [{ key: ++last, time: new Date(), app: app, icon: icon, title: title, text: text }, ...list].slice(0, 100) }
    function remove(key) { list = list.filter(e => e.key !== key) }
    function clear() { list = [] }
}
