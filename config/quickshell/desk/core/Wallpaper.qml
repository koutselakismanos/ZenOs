import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desk-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.night

    // The old picture stays underneath while the new one fades in over it.
    readonly property string wall: Theme.wall
    function show() {
        under.source = over.source;
        fade.stop();
        over.opacity = 0;
        over.source = Quickshell.shellPath("assets/wall-" + wall + ".jpg");
        // A picture already in memory is ready at once and reports no change.
        if (over.status === Image.Ready) fade.restart();
    }
    onWallChanged: show()
    Component.onCompleted: show()

    Image {
        id: under
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
    }
    Image {
        id: over
        anchors.fill: parent
        opacity: 0
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: if (status === Image.Ready && opacity === 0) fade.restart()
    }
    NumberAnimation { id: fade; target: over; property: "opacity"; from: 0; to: 1; duration: 600; easing.type: Easing.InOutQuad }
}
