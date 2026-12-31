import QtQuick
import QtQuick.Effects
import Quickshell.Hyprland
import qs.core

Item {
    id: root
    property var bar
    implicitWidth: 32
    implicitHeight: column.height

    // Negative or past 9 means somewhere the bar has no number for: the marker fades out where it was.
    readonly property bool marked: Desk.current >= 1 && Desk.current <= Desk.count
    property int place: 1
    function follow() { if (marked) place = Desk.current }
    onMarkedChanged: follow()
    Connections { target: Desk; function onCurrentChanged() { root.follow() } }
    Component.onCompleted: follow()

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

    Item {
        y: (root.place - 1) * 35
        width: 32
        height: 32
        opacity: root.marked ? 1 : 0
        Behavior on y { NumberAnimation { duration: 450; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
        Behavior on opacity { NumberAnimation { duration: Theme.quick } }
        RectangularShadow { anchors.fill: parent; radius: 10; blur: 10; spread: -2; offset.y: 3; color: Qt.alpha(Theme.accent, .5) }
        Rectangle { anchors.fill: parent; radius: 10; color: Theme.accent }
        Lip { anchors.fill: parent; radius: 10; opacity: .6 }
    }

    Column {
        id: column
        spacing: 3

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
                over: current ? "transparent" : Theme.fill
                idle: "transparent"
                tip: Desk.title(n) || "Workspace " + n
                detail: [...new Set(windows.map(t => Desk.appName(t)))].join(", ")
                shortcut: Desk.mod + " " + n
                cap: String(n)
                onClicked: { Desk.dismiss(); Desk.go(n) }

                Label {
                    anchors.centerIn: parent
                    text: button.n
                    color: button.current ? "white" : button.hovered ? Theme.text : Theme.dim
                    opacity: button.current || button.windows.length ? 1 : .7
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
}
