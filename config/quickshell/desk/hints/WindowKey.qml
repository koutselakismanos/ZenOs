import QtQuick
import qs.core
import qs.bar

// The letter that focuses a window, and what else Mod does to the focused one.
Item {
    id: root
    property string letter
    property bool current

    width: 56
    height: 56

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: root.current ? Theme.accent : Theme.shell
        border { width: 1; color: Theme.edge }
        Lip { anchors.fill: parent; radius: parent.radius }
        Label { anchors.centerIn: parent; text: root.letter; color: root.current ? "white" : Theme.text; font.pixelSize: 26; weight: 600 }
    }
    Rectangle {
        visible: root.current
        anchors { top: parent.bottom; topMargin: 10; horizontalCenter: parent.horizontalCenter }
        width: actions.width + 30
        height: 40
        radius: 12
        color: Theme.shell
        border { width: 1; color: Theme.edge }
        Lip { anchors.fill: parent; radius: parent.radius }
        Row {
            id: actions
            anchors.centerIn: parent
            spacing: 22
            Repeater {
                model: [["Q", "Close"], ["F", "Fill"], ["V", "Float"], ["Shift −", "Tuck away"]]
                Row {
                    required property var modelData
                    spacing: 7
                    Label { text: modelData[0]; color: Theme.accentText; font.pixelSize: 14; weight: 600 }
                    Label { text: modelData[1]; font.pixelSize: 14 }
                }
            }
        }
    }
}
