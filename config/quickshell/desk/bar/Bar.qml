import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.core
import qs.services

// The left bar. The window is wide enough for the widest panel and never resizes; the mask lets clicks through.
PanelWindow {
    id: win
    WlrLayershell.namespace: "desk-bar"
    anchors { left: true; top: true; bottom: true }
    implicitWidth: Theme.barWidth + 748 + 48
    exclusiveZone: Theme.barWidth
    color: "transparent"

    readonly property bool here: screen.name === Desk.monitorName
    readonly property bool paneOpen: here && Desk.pane !== ""
    readonly property bool hints: here && Desk.hints

    property var tipped: null
    function showTip(button) { tipped = button }
    function untip(button) { if (tipped === button) tipped = null }

    mask: Region {
        item: strip
        Region { item: slab.area }
    }

    WlrLayershell.keyboardFocus: paneOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    HyprlandFocusGrab {
        active: win.paneOpen
        windows: [win]
        onCleared: Desk.dismiss()
    }

    Slab {
        id: slab
        height: win.height
        want: win.paneOpen ? Desk.pane : (win.here && !Desk.pane && !Notifs.dnd && Notifs.banners.length ? "banners" : "")
        maxHeight: Math.min(win.height, 780)
    }

    Rectangle {
        id: strip
        width: Theme.barWidth
        height: parent.height
        color: Theme.shell

        // Hairline and lit top edge. The line stops where a panel joins the bar.
        Rectangle { x: parent.width - 1; width: 1; height: slab.open ? slab.jointTop : parent.height; color: Theme.edge }
        Rectangle { width: parent.width - 1; height: 1; color: Theme.lip }

        Workspaces {
            bar: win
            anchors { top: parent.top; topMargin: 6; horizontalCenter: parent.horizontalCenter }
        }

        Column {
            anchors { bottom: parent.bottom; bottomMargin: 6; horizontalCenter: parent.horizontalCenter }
            spacing: 3

            BarButton {
                bar: win
                tip: "All workspaces"
                shortcut: "Tap " + Desk.mod
                cap: "Tap " + Desk.mod
                // "overview toggle" only closes an open panel, so close it first.
                onClicked: { if (Desk.pane) Desk.dismiss(); Desk.run("overview toggle") }
                Glyph { anchors.centerIn: parent; path: Icons.grid; color: parent.hovered ? Theme.text : Theme.dim }
            }
            BarButton {
                bar: win
                tip: "Screenshot"
                shortcut: Desk.mod + " Shift S"
                cap: "Shift S"
                onClicked: Desk.takeShot()
                Glyph { anchors.centerIn: parent; path: Icons.shot; color: parent.hovered ? Theme.text : Theme.dim }
            }
            BarButton {
                bar: win
                tip: "How the computer is doing"
                shortcut: Desk.mod + " M"
                cap: "M"
                open: win.paneOpen && Desk.pane === "system"
                onClicked: Desk.togglePane("system")
                Row {
                    anchors.centerIn: parent
                    height: 14
                    spacing: 1.5
                    Repeater {
                        model: 5
                        Rectangle {
                            required property int index
                            readonly property real load: Sys.history[Sys.history.length - 5 + index] ?? 0
                            anchors.bottom: parent.bottom
                            width: 2.5
                            radius: 1.25
                            height: 4 + 6 * Math.min(1, load * 1.6)
                            color: parent.parent.hovered || parent.parent.open ? Theme.text : Theme.dim
                        }
                    }
                }
            }
            BarButton {
                bar: win
                tip: Notifs.dnd ? "Notifications, do not disturb" : "Notifications"
                shortcut: Desk.mod + " N"
                cap: "N"
                open: win.paneOpen && Desk.pane === "inbox"
                onClicked: Desk.togglePane("inbox")
                Glyph { anchors.centerIn: parent; path: Notifs.dnd ? Icons.bellOff : Icons.bell; color: parent.hovered || parent.open ? Theme.text : Theme.dim }
                Rectangle {
                    visible: Notifs.unread && !Notifs.dnd
                    x: 18; y: 3
                    width: 11; height: 11; radius: 5.5
                    color: Theme.accentText
                    border { width: 2; color: Theme.shell }
                }
            }
            BarButton {
                bar: win
                height: 42
                tip: Qt.formatDate(clock.date, "dddd d MMMM")
                shortcut: Desk.mod + " D"
                cap: "D"
                open: win.paneOpen && Desk.pane === "clock"
                onClicked: Desk.togglePane("clock")
                SystemClock { id: clock; precision: SystemClock.Minutes }
                Label {
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatTime(clock.date, "HH") + "\n" + Qt.formatTime(clock.date, "mm")
                    lineHeight: .95
                    font.pixelSize: 14
                    font.features: ({ tnum: 1 })
                    weight: 550
                }
            }
        }
    }

    Rectangle {
        id: tip
        readonly property var from: win.tipped
        visible: !!from && !win.hints && !from.open
        x: Theme.barWidth + 8
        // Positions are not bindable through mapToItem, so take them when the tooltip opens.
        onFromChanged: if (from) y = Math.max(6, Math.min(win.height - height - 6, from.mapToItem(null, 0, from.height / 2).y - height / 2))
        width: words.width + 24
        height: words.height + 16
        radius: 11
        color: Theme.shell
        border { width: 1; color: Theme.edge }
        Lip { anchors.fill: parent; radius: parent.radius }
        Column {
            id: words
            anchors.centerIn: parent
            Label { text: tip.from?.tip ?? ""; font.pixelSize: 14; weight: 500; width: Math.min(implicitWidth, 320) }
            Label { text: tip.from?.detail ?? ""; visible: text !== ""; quiet: true; font.pixelSize: 14; width: Math.min(implicitWidth, 320) }
            Label { text: tip.from?.shortcut ?? ""; quiet: true; font.pixelSize: 14 }
        }
    }
}
