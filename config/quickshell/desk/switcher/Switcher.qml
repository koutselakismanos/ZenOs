import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.launcher

PanelWindow {
    id: win
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: { monitor = screen.name; Recent.note() }
    readonly property bool open: Desk.view === "switcher" && monitor === Desk.monitorName

    property string kind
    property var choices: []
    property int index: 0

    WlrLayershell.namespace: "desk-switcher"
    WlrLayershell.layer: WlrLayer.Overlay
    // For Escape. Mod+Tab itself arrives as a Hyprland event.
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    visible: open
    color: "transparent"

    function candidates(kind) {
        const all = Recent.sort(Desk.toplevels);
        if (kind === "window") return all.filter(t => Desk.appId(t) === Desk.appId(Desk.focused));
        return all.filter((t, i) => all.findIndex(o => Desk.appId(o) === Desk.appId(t)) === i);
    }

    function request(kind, step) {
        if (monitor !== Desk.monitorName) return;
        if (open && kind === win.kind) {
            index = (index + step + choices.length) % choices.length;
            return;
        }
        const list = candidates(kind);
        // With a window in use, the first one is where you already are.
        const here = !!Desk.focused && list.length && Desk.appId(list[0]) === Desk.appId(Desk.focused);
        if (!list.length || here && list.length < 2) return;
        win.kind = kind;
        choices = list;
        index = ((here ? step : step > 0 ? step - 1 : step) + list.length) % list.length;
        Desk.pane = "";
        Desk.view = "switcher";
    }

    function choose(t) {
        Desk.dismiss();
        after.target = t;
        after.restart();
    }
    // Focus only sticks once this window is gone.
    Timer { id: after; property var target; interval: 50; onTriggered: Desk.focusWindow(target) }

    Connections {
        target: Desk
        function onSwitchRequested(kind, step) { win.request(kind, step) }
        function onModReleased() { if (win.open) win.choose(win.choices[win.index]) }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Desk.dismiss()
        MouseArea { anchors.fill: parent; onClicked: Desk.dismiss() }

        Sheet {
            anchors.centerIn: parent
            width: tiles.width + 28
            height: tiles.height + 28
            Grid {
                id: tiles
                anchors.centerIn: parent
                columns: Math.max(1, Math.min(win.choices.length, Math.floor((win.width - 60) / 134)))
                spacing: 6
                Repeater {
                    model: win.open ? win.choices : []
                    Tile {
                        required property var modelData
                        required property int index
                        toplevel: modelData
                        name: win.kind === "window" ? modelData.title : Desk.appName(modelData)
                        selected: index === win.index
                        onChosen: win.choose(modelData)
                    }
                }
            }
        }
    }
}
