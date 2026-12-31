import QtQuick
import qs.core
import qs.hints

// One place in the dock: swells under the pointer and says what it is.
Item {
    id: root
    default property alias content: face.data
    property string name
    property string key
    property bool showKey: false
    property bool tip: true
    property real zoom: 1
    signal clicked(int button)

    width: 42 * zoom
    height: 42

    Item {
        id: face
        width: 42
        height: 42
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        scale: root.zoom
        transformOrigin: Item.Bottom
        opacity: press.pressed ? .75 : 1
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        id: press
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: (point, button) => root.clicked(button)
    }

    readonly property real above: 42 * Math.max(0, zoom - 1)

    Rectangle {
        visible: hover.hovered && !root.showKey && root.tip
        anchors { bottom: parent.top; bottomMargin: 16 + root.above; horizontalCenter: parent.horizontalCenter }
        width: label.implicitWidth + 22
        height: 30
        radius: 9
        color: Theme.text
        Label { id: label; anchors.centerIn: parent; text: root.name; color: Theme.night; font.pixelSize: 14; weight: 600 }
    }
    Keycap {
        visible: root.showKey && !!root.key
        anchors { bottom: parent.top; bottomMargin: 14; horizontalCenter: parent.horizontalCenter }
        text: root.key
    }
}
