import QtQuick
import Quickshell.Hyprland
import qs.core

Column {
    id: root
    property var bar
    spacing: 3

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real turned: 0
        onWheel: event => {
            turned += event.angleDelta.y;
            if (Math.abs(turned) < 120) return;
            const n = Math.max(1, Math.min(9, Desk.current + (turned > 0 ? -1 : 1)));
            turned = 0;
            if (n !== Desk.current) Desk.go(n);
        }
    }

    Repeater {
        model: Desk.count
        BarButton {
            id: button
            required property int index
            readonly property int n: index + 1
            readonly property bool current: n === Desk.current
            readonly property var windows: Desk.toplevels.filter(t => t.workspace?.id === n)
            readonly property bool urgent: Hyprland.workspaces.values.find(w => w.id === n)?.urgent ?? false

            bar: root.bar
            over: current ? Theme.hover : Theme.fill
            idle: current ? Theme.hover : "transparent"
            tip: Desk.title(n) || "Workspace " + n
            detail: [...new Set(windows.map(t => Desk.appName(t)))].join(", ")
            shortcut: Desk.mod + " " + n
            cap: String(n)
            onClicked: { Desk.dismiss(); Desk.go(n) }

            Label {
                anchors.centerIn: parent
                text: button.n
                color: button.current || button.hovered ? Theme.text : Theme.dim
                opacity: button.current || button.windows.length ? 1 : .6
                font.pixelSize: 15
                weight: button.current ? 650 : 500
            }
            Rectangle {
                visible: button.urgent
                anchors { top: parent.top; right: parent.right; margins: 3 }
                width: 6; height: 6; radius: 3
                color: "#ffb020"
            }
        }
    }

    BarButton {
        bar: root.bar
        tip: "Scratchpad"
        shortcut: Desk.mod + " −"
        cap: "−"
        onClicked: { Desk.dismiss(); Desk.togglePad() }
        Glyph { anchors.centerIn: parent; path: Icons.pad; color: parent.hovered ? Theme.text : Theme.dim }
        Rectangle {
            visible: Desk.toplevels.some(t => t.workspace?.name === "special:pad")
            anchors { top: parent.top; right: parent.right; margins: 4 }
            width: 5; height: 5; radius: 2.5
            color: Theme.dim
        }
    }
}
