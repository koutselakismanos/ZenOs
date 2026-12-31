import QtQuick
import qs.core

// An on/off pill. It only shows the state; whoever holds it takes the click.
Rectangle {
    id: root
    property bool on: false
    width: 38
    height: 22
    radius: 11
    color: on ? Theme.accent : Theme.edge
    Rectangle {
        y: 2; width: 18; height: 18; radius: 9
        color: "white"
        x: root.on ? 18 : 2
        Behavior on x { NumberAnimation { duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }
    }
}
