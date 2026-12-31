import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.bar

// What the keys do, shown while Mod is held. Takes no input at all.
PanelWindow {
    id: win
    // Read once: showing a window re-announces its screen, which would loop the binding.
    property string monitor
    Component.onCompleted: monitor = screen.name
    readonly property bool open: Desk.hints && !Desk.view && monitor === Desk.monitorName

    WlrLayershell.namespace: "desk-hints"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.left: Theme.barWidth
    visible: open
    color: "transparent"
    mask: Region {}

    Loader {
        anchors.fill: parent
        active: win.open
        sourceComponent: Item {
            id: all
            NumberAnimation on opacity { from: 0; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }

            Repeater {
                model: ScriptModel { values: Desk.visibleWindows().slice(0, 8) }
                WindowKey {
                    required property var modelData
                    required property int index
                    readonly property var box: Desk.box(modelData)
                    x: Math.round(box.x - win.screen.x - Theme.barWidth + box.w / 2 - width / 2)
                    y: Math.round(box.y - win.screen.y + box.h * .36 - height / 2)
                    z: current ? 1 : 0
                    letter: Desk.letters[index]
                    current: Desk.focused === modelData
                }
            }

            // Above the dock and its keys.
            Rectangle {
                anchors { bottom: parent.bottom; bottomMargin: 112; horizontalCenter: parent.horizontalCenter }
                width: keys.width + 44
                height: keys.height + 30
                radius: 16
                color: Theme.sheet
                border { width: 1; color: Theme.edge }
                Lip { anchors.fill: parent; radius: parent.radius }
                Grid {
                    id: keys
                    anchors.centerIn: parent
                    columns: 3
                    columnSpacing: 34
                    rowSpacing: 9
                    Repeater {
                        model: [["Space", "Launcher"], ["Tab", "Switch app"], ["`", "This app's windows"],
                                ["Arrows", "Next window"], ["Shift arrows", "Swap windows"], ["Shift 1-9", "Send window there"],
                                ["Enter", "New terminal"], ["Drag", "Move a window"], ["Right drag", "Resize a window"]]
                        Row {
                            required property var modelData
                            spacing: 10
                            Keycap { quiet: true; text: modelData[0]; width: Math.max(52, implicitWidth) }
                            Label { text: modelData[1]; font.pixelSize: 14; height: 22 }
                        }
                    }
                }
            }
        }
    }
}
