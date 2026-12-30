import Quickshell
import QtQuick
import qs.services

// An endlessly scrolling neon ticker.
Rectangle {
    id: root
    property bool running: true
    property bool reverse: false
    property real shift: 0
    readonly property string words: [Distro.name, Quickshell.env("USER"), "nagi", Theme.data.title || Theme.name,
        Media.player?.trackTitle ?? ""].filter(w => w).join("  \u2726  ").toUpperCase() + "  \u2726  "
    height: 30
    color: Theme.alpha(Theme.accent, 0.9)
    clip: true
    NumberAnimation on shift { from: 0; to: 1; duration: Math.max(4000, one.implicitWidth * 14); loops: Animation.Infinite; running: root.running }
    Text { id: one; visible: false; text: root.words; font: row.sample }
    Row {
        id: row
        readonly property font sample: Qt.font({ family: Theme.font, pixelSize: 14, weight: Font.Black, letterSpacing: 3 })
        anchors.verticalCenter: parent.verticalCenter
        x: -(root.reverse ? 1 - root.shift : root.shift) * one.implicitWidth
        Repeater {
            model: one.implicitWidth > 0 ? Math.ceil(root.width / one.implicitWidth) + 2 : 0
            Text { text: root.words; color: Theme.onAccent; font: row.sample }
        }
    }
}
