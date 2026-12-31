import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.core

// A wallpaper, small and round.
ClippingRectangle {
    id: root
    property string wall
    implicitWidth: 32
    implicitHeight: 32
    radius: width / 2
    color: Theme.fill
    Image {
        anchors.fill: parent
        source: Quickshell.shellPath("assets/wall-" + root.wall + ".jpg")
        sourceSize: Qt.size(128, 80)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
