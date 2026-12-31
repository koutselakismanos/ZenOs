import QtQuick
import Quickshell.Services.Notifications
import qs.core
import qs.services

Tap {
    id: root
    property var note
    property real now: 0
    property bool banner: false
    readonly property bool urgent: note?.urgency === NotificationUrgency.Critical

    // Only local pictures: the shell never fetches anything from the network.
    function local(source) {
        if (!source) return "";
        if (source.startsWith("/")) return "file://" + source;
        return /^(file|image|data):/.test(source) ? source : "";
    }
    readonly property string picture: note ? local(note.image) || local(note.appIcon) || Desk.iconPath(note.appIcon.includes(":") ? "" : note.appIcon) || Desk.iconPath(note.desktopEntry) : ""
    readonly property var buttons: note ? note.actions.filter(a => a.identifier !== "default") : []

    function age(then) {
        const minutes = Math.floor((now - then) / 60000);
        if (minutes < 1) return "Now";
        if (minutes < 60) return minutes + " min";
        if (minutes < 1440) return Math.floor(minutes / 60) + " h";
        return Qt.formatDate(new Date(then), "d MMM");
    }

    height: words.height + 26
    radius: 14
    idle: Theme.fill
    over: Theme.hover
    onClicked: Notifs.activate(note)
    Keys.onDeletePressed: Notifs.dismiss(note)

    Image {
        id: icon
        x: 12; y: 13
        width: 36; height: 36
        source: root.picture
        sourceSize: Qt.size(72, 72)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
    }
    Rectangle {
        anchors.fill: icon
        visible: !icon.visible
        radius: 9
        color: Theme.fill
        Glyph { anchors.centerIn: parent; path: Icons.app }
    }

    Column {
        id: words
        x: 60; y: 13
        width: root.width - x - 14
        spacing: 2

        Item {
            width: parent.width
            height: title.height
            Label { id: title; text: root.note?.summary ?? ""; width: parent.width - when.width - 8; weight: 600 }
            Label {
                id: when
                anchors { right: parent.right; baseline: title.baseline }
                visible: !root.banner && !root.hovered
                width: root.banner ? 16 : implicitWidth
                text: root.note && !root.banner ? root.age(Notifs.stamp(root.note)) : ""
                quiet: true
                font.pixelSize: 13
            }
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: root.note?.body ?? ""
            quiet: true
            wrapMode: Text.Wrap
            maximumLineCount: root.banner ? 3 : 6
        }
        Flow {
            width: parent.width
            visible: root.buttons.length > 0
            topPadding: 8
            spacing: 6
            Repeater {
                model: root.buttons
                Tap {
                    required property var modelData
                    width: Math.min(words.width, label.implicitWidth + 26)
                    height: 30
                    idle: Theme.fill
                    onClicked: { Notifs.hide(root.note); modelData.invoke() }
                    Label { id: label; anchors.centerIn: parent; width: parent.width - 26; horizontalAlignment: Text.AlignHCenter; text: parent.modelData.text; font.pixelSize: 14; weight: 500 }
                }
            }
        }
    }

    Tap {
        anchors { top: parent.top; right: parent.right; margins: 8 }
        width: 24; height: 24
        radius: 12
        visible: root.hovered || root.activeFocus || activeFocus
        idle: Theme.fill
        onClicked: Notifs.dismiss(root.note)
        Glyph { anchors.centerIn: parent; path: Icons.close; size: 14; stroke: 2.2 }
    }
}
