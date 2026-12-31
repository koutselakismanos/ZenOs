import QtQuick
import qs.core

// Anything clickable: pointer, hover fill, and reachable with the keyboard.
Rectangle {
    id: root
    signal clicked()
    readonly property bool hovered: hover.hovered
    property color idle: "transparent"
    property color over: Theme.hover

    radius: 9
    color: hovered ? over : idle
    activeFocusOnTab: true
    // Only the keyboard gives focus, so the ring never shows for mouse users.
    border.width: activeFocus ? 2 : 0
    border.color: Theme.accentText
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    MouseArea { anchors.fill: parent; onClicked: root.clicked() }
}
