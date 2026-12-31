import QtQuick
import Quickshell
import qs.core
import qs.services

Item {
    id: root
    property real maxHeight
    implicitWidth: 370
    implicitHeight: Math.min(maxHeight, head.height + 48 + (Notifs.list.length ? groups.height + 8 : 150))

    // One entry per app, the app with the newest notification first.
    readonly property var apps: {
        const by = new Map();
        for (const n of Notifs.list) {
            const name = n.appName || "Other";
            if (!by.has(name)) by.set(name, []);
            by.get(name).push(n);
        }
        return [...by.keys()];
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        id: head
        x: 24; y: 24
        width: parent.width - 48
        spacing: 16

        Item {
            width: parent.width
            height: 26
            Label { text: "Notifications"; font.pixelSize: 20; weight: 600; anchors.verticalCenter: parent.verticalCenter }
            Tap {
                visible: Notifs.list.length > 0
                anchors { right: parent.right; rightMargin: -10; verticalCenter: parent.verticalCenter }
                width: clearText.width + 20; height: 30
                radius: 8
                onClicked: Notifs.clear()
                Label { id: clearText; anchors.centerIn: parent; text: "Clear all"; quiet: true; font.pixelSize: 14; weight: 500 }
            }
        }

        Tap {
            width: parent.width
            height: 44
            radius: 13
            idle: Theme.fill
            onClicked: Notifs.dnd = !Notifs.dnd
            Label { text: "Do not disturb"; x: 14; anchors.verticalCenter: parent.verticalCenter; weight: 500 }
            Rectangle {
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                width: 38; height: 22; radius: 11
                color: Notifs.dnd ? Theme.accent : Theme.edge
                Rectangle {
                    y: 2; width: 18; height: 18; radius: 9
                    color: "white"
                    x: Notifs.dnd ? 18 : 2
                    Behavior on x { NumberAnimation { duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve } }
                }
            }
        }
    }

    Label {
        visible: !Notifs.list.length
        anchors { top: head.bottom; bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 24 }
        text: "Nothing new"
        quiet: true
    }

    Flickable {
        id: scroll
        visible: Notifs.list.length > 0
        anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom; topMargin: 8; bottomMargin: 24; leftMargin: 24; rightMargin: 24 }
        contentHeight: groups.height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        // Keep the focused card in view for keyboard users.
        readonly property Item focused: Window.activeFocusItem
        onFocusedChanged: {
            for (let p = focused; p; p = p.parent)
                if (p === contentItem) {
                    const y = focused.mapToItem(contentItem, 0, 0).y;
                    contentY = Math.max(0, Math.min(contentHeight - height, Math.max(y + focused.height - height, Math.min(contentY, y))));
                    return;
                }
        }

        Column {
            id: groups
            width: scroll.width
            Repeater {
                model: ScriptModel { values: root.apps }
                Column {
                    id: group
                    required property string modelData
                    width: groups.width
                    spacing: 8
                    Label { text: group.modelData; quiet: true; font.pixelSize: 14; weight: 500; topPadding: 8 }
                    Repeater {
                        model: ScriptModel { values: Notifs.list.filter(n => (n.appName || "Other") === group.modelData) }
                        NoteCard {
                            required property var modelData
                            note: modelData
                            now: clock.date.getTime()
                            width: group.width
                        }
                    }
                }
            }
        }
    }
}
