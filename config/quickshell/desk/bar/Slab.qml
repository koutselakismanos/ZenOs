import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.core

// The panel that grows out of the bar: one surface with it, rounded outwards, with a concave joint above.
Item {
    id: root
    // "", "clock", "inbox", "system" or "banners".
    property string want
    property real maxHeight
    // What is loaded: stays while the slab shrinks away.
    property string shown
    readonly property alias area: body

    property real w: want && content.item ? content.item.implicitWidth : 0
    property real h: want && content.item ? content.item.implicitHeight : 0
    Behavior on w { NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }
    Behavior on h { NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }

    readonly property real joint: Math.max(0, Math.min(20, w / 2, h))
    readonly property real round: Math.max(0, Math.min(22, w - joint, h))

    function drop() { if (!want && w < .5 && h < .5) shown = "" }
    onWantChanged: {
        if (want) shown = want;
        if (want && want !== "banners") keys.forceActiveFocus();
    }
    onWChanged: drop()
    onHChanged: drop()

    RectangularShadow {
        anchors.fill: body
        visible: root.w > 1
        radius: root.round
        blur: 30
        offset: Qt.vector2d(0, 10)
        color: Qt.rgba(4 / 255, 8 / 255, 18 / 255, .36)
    }

    Shape {
        x: Theme.barWidth
        y: root.height - root.h - root.joint
        visible: root.w > .5 && root.h > .5
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: Theme.shell
            startX: 0; startY: 0
            PathArc { x: root.joint; y: root.joint; radiusX: root.joint; radiusY: root.joint; direction: PathArc.Counterclockwise }
            PathLine { x: root.w - root.round; y: root.joint }
            PathArc { x: root.w; y: root.joint + root.round; radiusX: root.round; radiusY: root.round }
            PathLine { x: root.w; y: root.joint + root.h }
            PathLine { x: 0; y: root.joint + root.h }
            PathLine { x: 0; y: 0 }
        }
    }

    Item {
        id: body
        x: Theme.barWidth
        y: root.height - height
        width: root.w
        height: root.h
        clip: true

        // Clicks on empty parts of the panel stay in the panel.
        MouseArea { anchors.fill: parent }

        FocusScope {
            id: keys
            width: content.width
            height: content.height
            y: body.height - height
            focus: true
            Keys.onEscapePressed: Desk.dismiss()
            // Arrows walk through the controls; sliders take left and right first.
            Keys.onPressed: event => {
                const forward = event.key === Qt.Key_Down || event.key === Qt.Key_Right;
                if (!forward && event.key !== Qt.Key_Up && event.key !== Qt.Key_Left) return;
                const from = Window.activeFocusItem ?? keys;
                from.nextItemInFocusChain(forward)?.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                event.accepted = true;
            }

            Loader {
                id: content
                sourceComponent: ({ clock, inbox, system, banners })[root.shown] ?? null
                onLoaded: fade.restart()
                NumberAnimation { id: fade; target: content; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
            }
        }
    }

    Component { id: clock; ClockPane {} }
    Component { id: inbox; InboxPane { maxHeight: root.maxHeight } }
    Component { id: system; SystemPane {} }
    Component { id: banners; Banners {} }
}
