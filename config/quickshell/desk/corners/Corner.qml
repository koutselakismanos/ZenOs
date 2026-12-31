import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.core

Scope {
    id: root
    property var screen
    property int at
    readonly property bool onLeft: at % 2 === 0
    readonly property bool onTop: at < 2
    readonly property string action: Desk.corners[at] ?? ""

    // True once it has fired, until the pointer has left.
    property bool spent: false
    // A view that opens lands on top of the corners, so they are shown again above it.
    property bool raising: false

    // A full-screen window keeps the whole screen to itself. A maximized one does not.
    readonly property bool covered: {
        const m = Hyprland.monitors.values.find(m => m.name === hot.monitor);
        const inView = [m?.activeWorkspace?.id, m?.lastIpcObject?.specialWorkspace?.id || undefined];
        return Desk.toplevels.some(t => t.workspace && inView.includes(t.workspace.id) && (t.lastIpcObject?.fullscreen & 2));
    }

    function fire() {
        spent = true;
        if (action === "workspaces") Desk.toggleView("overview");
        else if (action === "windows") Desk.toggleView("appwindows");
        else if (action === "apps") Desk.toggleView("launcher");
        else if (action === "desktop") { Desk.dismiss(); Desk.toggleDesktop() }
    }

    Connections { target: Desk; function onViewChanged() { if (Desk.view) { root.raising = true; raise.restart() } } }
    Timer { id: raise; interval: 40; onTriggered: root.raising = false }
    Timer { id: wait; interval: 150; onTriggered: root.fire() }
    // Showing the corner again makes the pointer leave and come back at once, which is not leaving.
    Timer { id: away; interval: 60; onTriggered: root.spent = false }

    PanelWindow {
        id: hot
        // Read once: showing a window re-announces its screen, which would loop the binding.
        property string monitor
        Component.onCompleted: monitor = screen.name

        screen: root.screen
        WlrLayershell.namespace: "desk-corner"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors { top: root.onTop; bottom: !root.onTop; left: root.onLeft; right: !root.onLeft }
        implicitWidth: 4
        implicitHeight: 4
        visible: root.action !== "" && !root.covered && !root.raising
        color: "transparent"
        onVisibleChanged: if (!visible) { wait.stop(); if (!root.raising) root.spent = false }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onEntered: { away.stop(); if (!root.spent && !pressedButtons) wait.restart() }
            onExited: { wait.stop(); if (!root.raising) away.restart() }
            // A click is not a push.
            onPressed: { wait.stop(); root.spent = true }
        }
    }

    // The glow that says why something is about to happen.
    PanelWindow {
        screen: root.screen
        WlrLayershell.namespace: "desk-corner"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors { top: root.onTop; bottom: !root.onTop; left: root.onLeft; right: !root.onLeft }
        implicitWidth: 88
        implicitHeight: 88
        visible: glow.opacity > 0 && !root.raising
        color: "transparent"
        mask: Region {}

        Canvas {
            id: glow
            anchors.fill: parent
            transformOrigin: root.onTop ? (root.onLeft ? Item.TopLeft : Item.TopRight) : (root.onLeft ? Item.BottomLeft : Item.BottomRight)
            opacity: wait.running ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: wait.running ? Theme.quick : Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }
            NumberAnimation { id: grow; target: glow; property: "scale"; from: .3; to: 1; duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
            Connections { target: wait; function onRunningChanged() { if (wait.running) grow.restart() } }

            readonly property color tint: Theme.accent
            onTintChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"), x = root.onLeft ? 0 : width, y = root.onTop ? 0 : height;
                const g = c.createRadialGradient(x, y, 0, x, y, width);
                g.addColorStop(0, Qt.rgba(tint.r, tint.g, tint.b, 1));
                g.addColorStop(.45, Qt.rgba(tint.r, tint.g, tint.b, .7));
                g.addColorStop(1, Qt.rgba(tint.r, tint.g, tint.b, 0));
                c.reset();
                c.fillStyle = g;
                c.fillRect(0, 0, width, height);
            }
        }
    }
}
