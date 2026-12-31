import QtQuick
import qs.core
import qs.hints

// One place in the dock: lifts under the pointer and says what it is.
Item {
    id: root
    default property alias content: face.data
    property string name
    property string key
    property bool showKey: false
    signal clicked(int button)

    width: 42
    height: 42

    Item {
        id: face
        width: parent.width
        height: parent.height
        y: hover.hovered ? -3 : 0
        Behavior on y { NumberAnimation { duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: (point, button) => root.clicked(button)
    }

    Rectangle {
        visible: hover.hovered && !root.showKey
        anchors { bottom: parent.top; bottomMargin: 16; horizontalCenter: parent.horizontalCenter }
        width: tip.implicitWidth + 22
        height: 30
        radius: 9
        color: Theme.text
        Label { id: tip; anchors.centerIn: parent; text: root.name; color: Theme.night; font.pixelSize: 14; weight: 600 }
    }
    Keycap {
        visible: root.showKey && !!root.key
        anchors { bottom: parent.top; bottomMargin: 14; horizontalCenter: parent.horizontalCenter }
        text: root.key
    }
}
