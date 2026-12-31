import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

// Clipboard history. Choosing something copies it and pastes it into the window you were in.
Scope {
    id: root
    property var screen
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: { monitor = screen.name; Clips.start() }
    readonly property bool open: Desk.view === "clipboard" && monitor === Desk.monitorName

    // The window in front when the history was opened.
    property var target: null
    // True from a choice until it has been pasted.
    property bool choosing: false
    onOpenChanged: {
        if (!open) return;
        target = Desk.visibleWindows().includes(Desk.focused) ? Desk.focused : null;
        choosing = false;
        Clips.load();
    }

    function choose(item) {
        if (!item) return;
        choosing = true;
        Desk.dismiss();
        Clips.copy(item.id);
    }
    function paste() {
        if (!target || !Desk.toplevels.includes(target)) { note.show("Copied"); return }
        const terminal = /foot|ghostty|kitty|ptyxis|alacritty|wezterm|konsole|terminal|console|kgx|xterm/i.test(Desk.appId(target));
        Desk.lua(`hl.dsp.send_shortcut({ mods = "${terminal ? "CTRL SHIFT" : "CTRL"}", key = "V", ${Desk.where(target)} })`);
    }
    Connections {
        target: Clips
        function onCopied(ok) {
            if (!root.choosing) return;
            root.choosing = false;
            if (ok) after.restart(); else note.show("Could not copy");
        }
    }
    // Focus only returns once this window is gone.
    Timer { id: after; interval: 120; onTriggered: root.paste() }

    PanelWindow {
        screen: root.screen
        WlrLayershell.namespace: "desk-clipboard"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        margins.left: Theme.barWidth
        visible: root.open
        color: "transparent"

        Loader {
            anchors.fill: parent
            active: root.open
            focus: true
            sourceComponent: History { onChosen: item => root.choose(item) }
        }
    }

    // A small word when there is nowhere to paste.
    PanelWindow {
        id: note
        screen: root.screen
        function show(text) { words.text = text; visible = true; gone.restart() }
        WlrLayershell.namespace: "desk-clipboard-note"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors.bottom: true
        margins.bottom: 40
        implicitWidth: words.implicitWidth + 32
        implicitHeight: 38
        visible: false
        color: "transparent"
        mask: Region {}
        Rectangle {
            anchors.fill: parent
            radius: 19
            color: Theme.solid
            border { width: 1; color: Theme.edge }
            Label { id: words; anchors.centerIn: parent; weight: 600 }
        }
        Timer { id: gone; interval: 1500; onTriggered: note.visible = false }
    }
}
