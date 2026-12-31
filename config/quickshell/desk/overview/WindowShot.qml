import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.launcher

// One window as a picture, with its title and where it is.
Item {
    id: root
    property var toplevel
    property string place
    property real pictureHeight
    property bool selected: false
    signal pointed()
    signal chosen()

    // The picture keeps the window's own shape.
    readonly property var box: Desk.box(toplevel)
    readonly property real ratio: box.w > 0 && box.h > 0 ? box.w / box.h : width / Math.max(1, pictureHeight)

    height: pictureHeight + 52

    ClippingRectangle {
        id: picture
        width: Math.min(root.width, root.pictureHeight * root.ratio)
        height: width / root.ratio
        x: (root.width - width) / 2
        y: root.pictureHeight - height
        radius: 10
        color: Theme.pane

        AppIcon {
            anchors.centerIn: parent
            size: Math.min(64, parent.height * .5)
            source: Desk.appIcon(root.toplevel)
            visible: !copy.hasContent
        }
        ScreencopyView {
            id: copy
            anchors.fill: parent
            captureSource: root.toplevel.wayland
            live: true
        }
    }
    Rectangle {
        anchors { fill: picture; margins: -3 }
        radius: 13
        color: "transparent"
        border { width: root.selected ? 2.5 : 1; color: root.selected ? "white" : Qt.rgba(1, 1, 1, .2) }
    }

    Label {
        y: root.pictureHeight + 10
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.toplevel.title || Desk.appName(root.toplevel)
        color: "white"
        weight: 600
    }
    Label {
        y: root.pictureHeight + 31
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.place
        color: Qt.rgba(1, 1, 1, .7)
        font.pixelSize: 14
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.pointed()
        onClicked: root.chosen()
    }
}
