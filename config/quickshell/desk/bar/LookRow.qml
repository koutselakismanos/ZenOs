import QtQuick
import qs.core

// The wallpaper, and light or dark.
Column {
    id: root
    topPadding: 8
    spacing: 8

    Item {
        width: parent.width
        height: 26
        Label { text: "Look"; quiet: true; font.pixelSize: 14; weight: 500; anchors.verticalCenter: parent.verticalCenter }
        Tap {
            anchors { right: parent.right; rightMargin: -6 }
            width: words.implicitWidth + 58
            height: 26
            onClicked: Theme.setLook(Theme.wall, !Theme.light)
            Label { id: words; x: 8; anchors.verticalCenter: parent.verticalCenter; text: "Light"; font.pixelSize: 14 }
            Switch { anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } on: Theme.light }
        }
    }
    Row {
        x: -4
        spacing: (root.width + 8 - 4 * 40) / 3
        Repeater {
            model: Object.keys(Theme.walls)
            Tap {
                id: choice
                required property string modelData
                width: 40; height: 40; radius: 20
                over: "transparent"
                onClicked: Theme.setLook(modelData, Theme.light)
                Swatch { anchors.centerIn: parent; wall: choice.modelData; scale: choice.hovered ? 1.08 : 1 }
                Rectangle {
                    anchors.fill: parent
                    visible: Theme.wall === choice.modelData && !choice.activeFocus
                    radius: 20
                    color: "transparent"
                    border { width: 2; color: Theme.accentText }
                }
            }
        }
    }
}
