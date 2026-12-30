import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import qs.services
import qs.widgets

// Volume and brightness bubble with a ring, top centre.
PanelWindow {
    id: root
    property real value: 0
    property string icon: "\uf028"
    property bool shown: false
    property bool armed: false

    screen: Ui.screen
    visible: shown || card.opacity > 0.01
    anchors.top: true
    margins.top: 60
    implicitWidth: 150
    implicitHeight: 160
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "nagi-popup"
    mask: Region {}

    function show(v, glyph) {
        if (!armed) return;
        value = v; icon = glyph; shown = true; hide.restart(); ring.requestPaint();
    }
    Timer { interval: 1500; running: true; onTriggered: root.armed = true }
    Timer { id: hide; interval: 1400; onTriggered: root.shown = false }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    Connections {
        target: Pipewire.defaultAudioSink?.audio ?? null
        function onVolumeChanged() { const a = Pipewire.defaultAudioSink.audio; root.show(a.volume, a.muted ? "\uf026" : "\uf028"); }
        function onMutedChanged() { const a = Pipewire.defaultAudioSink.audio; root.show(a.volume, a.muted ? "\uf026" : "\uf028"); }
    }
    IpcHandler {
        target: "osd"
        function brightness(): void { bright.running = true; }
    }
    Process {
        id: bright
        command: ["sh", "-c", "brightnessctl -m -c backlight | cut -d, -f4 | tr -d %"]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) root.show(parseInt(text) / 100, "\uf185") }
    }

    Card {
        id: card
        anchors.centerIn: parent
        width: 128; height: 140
        radius: Theme.radius
        color: Theme.panel
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
        Canvas {
            id: ring
            width: 92; height: 92
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 14 }
            onPaint: {
                const g = getContext("2d");
                g.reset();
                g.lineWidth = 8; g.lineCap = "round";
                g.strokeStyle = Theme.alpha(Theme.foreground, 0.18);
                g.beginPath(); g.arc(46, 46, 40, 0, 2 * Math.PI); g.stroke();
                g.strokeStyle = Theme.accent;
                g.beginPath(); g.arc(46, 46, 40, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * Math.min(1, root.value)); g.stroke();
            }
            Icon { anchors.centerIn: parent; text: root.icon; font.pixelSize: 28; color: Theme.accent }
        }
        Label { anchors { bottom: parent.bottom; bottomMargin: 10; horizontalCenter: parent.horizontalCenter } text: Math.round(root.value * 100) + "%"; font.bold: true }
    }
}
