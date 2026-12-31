pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.core

// The notification daemon: what is kept, what is showing as a banner, and do not disturb.
Singleton {
    id: root

    property bool dnd: false
    property bool unread: false
    property var banners: []
    property var stamps: ({})
    // Newest first.
    readonly property var list: server.trackedNotifications.values.slice().sort((a, b) => stamp(b) - stamp(a) || b.id - a.id)

    function stamp(n) { return stamps[n.id] ?? 0 }
    function hide(n) { banners = banners.filter(b => b !== n) }
    // A banner that timed out stays in the inbox unless the app asked not to be kept.
    function expire(n) { hide(n); if (n.transient) n.expire() }
    function dismiss(n) { hide(n); n.dismiss() }
    function clear() { for (const n of list) dismiss(n) }
    function defaultAction(n) { return n.actions.find(a => a.identifier === "default") }
    function activate(n) {
        const a = defaultAction(n);
        hide(n);
        if (a) a.invoke();
    }

    onDndChanged: if (dnd) banners = []

    Connections {
        target: Desk
        function onPaneChanged() {
            if (!Desk.pane) return;
            for (const b of root.banners.slice()) root.expire(b);
            if (Desk.pane === "inbox") root.unread = false;
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        keepOnReload: true
        onNotification: n => {
            if (n.transient && (root.dnd || Desk.pane)) return;
            root.stamps = Object.assign({}, root.stamps, { [n.id]: Date.now() });
            n.closed.connect(() => root.hide(n));
            n.tracked = true;
            if (n.lastGeneration) return;
            if (Desk.pane !== "inbox") root.unread = true;
            if (!root.dnd && !Desk.pane) root.banners = [n, ...root.banners].slice(0, 3);
        }
    }
}
