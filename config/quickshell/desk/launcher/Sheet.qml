import QtQuick
import QtQuick.Effects
import qs.core
import qs.bar

// The floating surface of the launcher and the switcher.
Item {
    default property alias content: body.data

    RectangularShadow {
        anchors.fill: parent
        radius: 20
        blur: 40
        offset.y: 16
        spread: -4
        color: Theme.shade
    }
    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Theme.sheet
        border { width: 1; color: Theme.edge }
    }
    Lip { anchors.fill: parent; radius: 20 }
    // A click on the sheet is not a click beside it.
    MouseArea { anchors.fill: parent }
    Item { id: body; anchors.fill: parent }
}
