import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import qs.services
import qs.widgets

Popup {
    id: root
    name: "control"
    align: "right"
    cardWidth: 360
    cardHeight: col.implicitHeight + 32

    property bool wifi: false
    property bool bluetooth: false
    property real brightness: -1
    onOpened: probe.running = true

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    Process {
        id: probe
        command: ["sh", "-c", "nmcli radio wifi 2>/dev/null || echo none; bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off; brightnessctl -m -c backlight 2>/dev/null | cut -d, -f4 | tr -d %"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.split("\n");
                root.wifi = l[0] === "enabled";
                root.bluetooth = l[1] === "on";
                root.brightness = l[2] ? parseInt(l[2]) / 100 : -1;
            }
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: 12
        Grid {
            width: parent.width
            columns: 2
            spacing: 10
            component Tile: TextButton { width: parent ? (parent.width - 10) / 2 : 0; implicitHeight: 48 }
            Tile { text: "\uf1eb  Wi-Fi"; active: root.wifi
                   onClicked: { root.wifi = !root.wifi; Quickshell.execDetached(["nmcli", "radio", "wifi", root.wifi ? "on" : "off"]); } }
            Tile { text: "\uf293  Bluetooth"; active: root.bluetooth
                   onClicked: { root.bluetooth = !root.bluetooth; Quickshell.execDetached(["bluetoothctl", "power", root.bluetooth ? "on" : "off"]); } }
            Tile { text: "\uf1f6  Do not disturb"; active: Notifs.dnd; onClicked: Notifs.dnd = !Notifs.dnd }
            Tile { text: "\uf0ea  Clipboard"; onClicked: Ui.panel = "clipboard" }
            Tile { text: "\uf005  Max mode"; active: Config.maximal; onClicked: Config.maximal = !Config.maximal }
            Tile { text: "\uf03e  Themes"; onClicked: Ui.panel = "themes" }
            Tile { text: "\uf125  Screenshot"; onClicked: { Ui.close(); Ui.shooting = true; } }
        }
        Slider {
            width: parent.width
            icon: "\uf028"
            value: Pipewire.defaultAudioSink?.audio?.volume ?? 0
            onMoved: v => { if (Pipewire.defaultAudioSink?.audio) Pipewire.defaultAudioSink.audio.volume = v; }
        }
        Slider {
            width: parent.width
            icon: "\uf130"
            value: Pipewire.defaultAudioSource?.audio?.volume ?? 0
            onMoved: v => { if (Pipewire.defaultAudioSource?.audio) Pipewire.defaultAudioSource.audio.volume = v; }
        }
        Slider {
            width: parent.width
            visible: root.brightness >= 0
            icon: "\uf185"
            value: root.brightness
            onMoved: v => { root.brightness = v; Quickshell.execDetached(["brightnessctl", "-c", "backlight", "set", Math.max(2, Math.round(v * 100)) + "%"]); }
        }
        MediaPill { width: parent.width; visible: Media.player !== null }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14
            IconButton { size: 42; icon: "\uf023"; onClicked: { Ui.close(); Ui.locked = true; } }
            IconButton { size: 42; icon: "\uf013"; onClicked: Ui.panel = "welcome" }
            IconButton { size: 42; icon: "\uf011"; onClicked: Ui.panel = "logout" }
        }
    }
}
