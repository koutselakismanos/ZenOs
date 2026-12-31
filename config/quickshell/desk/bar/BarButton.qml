import QtQuick
import qs.core

Tap {
    id: root
    property var bar
    property string tip
    property string detail
    property string shortcut
    property string cap
    property bool open: false

    width: 32
    height: 32
    radius: 10
    over: Theme.fill
    color: open || hovered ? over : idle
    activeFocusOnTab: false

    onHoveredChanged: hovered ? wait.restart() : (wait.stop(), bar.untip(root))
    onClicked: { wait.stop(); bar.untip(root) }
    Timer { id: wait; interval: 400; onTriggered: root.bar.showTip(root) }

    // Past the right edge of the bar, outside the input mask.
    Rectangle {
        visible: root.bar.hints && root.cap !== ""
        x: root.width + 11
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(24, key.implicitWidth + 14)
        height: 24
        radius: 7
        color: Theme.text
        Label { id: key; anchors.centerIn: parent; text: root.cap; color: Theme.night; font.pixelSize: 13; weight: 600 }
    }
}
