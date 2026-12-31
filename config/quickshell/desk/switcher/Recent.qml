pragma Singleton
import QtQuick
import Quickshell
import qs.core

// Window addresses, most recently used first.
Singleton {
    id: root
    property var addresses: []

    function note() {
        const a = Desk.focused?.address;
        if (a) addresses = [a, ...addresses.filter(x => x !== a)];
    }
    // Windows never focused since the shell started keep Hyprland's own order.
    function rank(t) {
        const i = addresses.indexOf(t.address);
        return i >= 0 ? i : 1000 + (t.lastIpcObject?.focusHistoryID ?? 0);
    }
    function sort(windows) { return windows.slice().sort((a, b) => rank(a) - rank(b)) }

    Component.onCompleted: note()
    Connections { target: Desk; function onFocusedChanged() { root.note() } }
}
