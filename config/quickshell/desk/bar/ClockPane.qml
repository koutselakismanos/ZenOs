import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.core

// Three columns: time and calendar, music and battery, switches and sound.
Item {
    id: root
    readonly property var player: ({ trackTitle: "Late swim", trackArtist: "The Harbour Lights", trackArtUrl: "file:///dots/config/quickshell/desk/assets/wall-dusk.jpg", canTogglePlaying: true, isPlaying: true })
    readonly property var unused: {
        const all = Mpris.players.values.filter(p => p.playbackState !== MprisPlaybackState.Stopped && p.trackTitle);
        return all.find(p => p.isPlaying) ?? all[0] ?? null;
    }
    readonly property var battery: UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property bool middle: !!player || !!battery

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var bluetooth: Bluetooth.defaultAdapter
    readonly property var sink: Pipewire.defaultAudioSink

    implicitWidth: middle ? 748 : 502
    implicitHeight: Math.max(left.height, centre.height, right.height) + 48

    SystemClock { id: clock; precision: SystemClock.Minutes }
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    Column {
        id: left
        x: 24; y: 24
        width: 236

        Label {
            x: -3
            text: Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: 66
            font.letterSpacing: -2
            weight: 250
        }
        Label { text: Qt.formatDate(clock.date, "dddd d MMMM"); quiet: true; font.pixelSize: 16 }
        Calendar { today: clock.date; width: parent.width }
    }

    Column {
        id: centre
        visible: root.middle
        x: 284; y: 26
        width: 214
        spacing: 16

        MusicCard { visible: !!root.player; player: root.player; width: parent.width }
        Rectangle {
            visible: !!root.battery
            width: parent.width
            height: 56
            radius: 16
            color: Theme.fill
            Glyph { x: 16; anchors.verticalCenter: parent.verticalCenter; path: Icons.battery; size: 20 }
            Label { x: 48; anchors.verticalCenter: parent.verticalCenter; text: "Battery"; weight: 500 }
            Label {
                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                text: Math.round((root.battery?.percentage ?? 0) * 100) + "%"
                quiet: true
            }
        }
    }

    Column {
        id: right
        x: root.implicitWidth - width - 24; y: 26
        width: 194
        spacing: 9

        Toggle {
            width: parent.width
            icon: Icons.wifi
            name: "Wi-Fi"
            available: !!root.wifi
            on: available && Networking.wifiEnabled
            detail: !available ? "Not available" : (on ? root.wifi.networks.values.find(n => n.connected)?.name ?? "" : "")
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Toggle {
            width: parent.width
            icon: Icons.bluetooth
            name: "Bluetooth"
            available: !!root.bluetooth
            on: root.bluetooth?.enabled ?? false
            detail: !available ? "Not available" : (on ? Bluetooth.devices.values.find(d => d.connected)?.name ?? "" : "")
            onClicked: root.bluetooth.enabled = !root.bluetooth.enabled
        }
        Volume { visible: !!root.sink?.audio; audio: root.sink?.audio ?? null; width: parent.width }
    }
}
