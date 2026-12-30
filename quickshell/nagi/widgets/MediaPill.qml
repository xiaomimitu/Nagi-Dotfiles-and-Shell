import QtQuick
import Quickshell.Widgets
import qs.services

Card {
    id: root
    readonly property var p: Media.player
    implicitWidth: 420
    implicitHeight: 64
    radius: Math.min(Theme.radius, 32)
    clip: true

    Timer { interval: 1000; repeat: true; running: root.visible && (root.p?.isPlaying ?? false); onTriggered: root.p.positionChanged() }

    // progress is the pill's own fill
    Rectangle {
        height: parent.height
        width: root.p && root.p.length > 0 ? parent.width * Math.min(1, root.p.position / root.p.length) : 0
        radius: root.radius
        color: Theme.alpha(Theme.accent, 0.16)
        Behavior on width { NumberAnimation { duration: 900 } }
    }
    ClippingRectangle {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 44; height: 44; radius: 22
        color: Theme.surface
        Image { anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(96, 96) }
        Icon { anchors.centerIn: parent; text: "\uf001"; visible: !(root.p?.trackArtUrl) }
        RotationAnimation on rotation { from: 0; to: 360; duration: 9000; loops: Animation.Infinite; running: true; paused: !(root.p?.isPlaying ?? false) }
    }
    Column {
        anchors { left: parent.left; leftMargin: 66; right: buttons.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        Label { width: parent.width; text: root.p?.trackTitle || "Nothing playing"; font.bold: true }
        Label { width: parent.width; text: root.p?.trackArtist ?? ""; color: Theme.muted; font.pixelSize: 11 }
        Label { visible: !!root.p; text: Media.time(root.p?.position) + " / " + Media.time(root.p?.length); color: Theme.muted; font.pixelSize: 10 }
    }
    Row {
        id: buttons
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 6
        IconButton { icon: "\uf048"; onClicked: if (root.p?.canGoPrevious) root.p.previous() }
        IconButton { icon: root.p?.isPlaying ? "\uf04c" : "\uf04b"; active: true; size: 38; onClicked: if (root.p?.canTogglePlaying) root.p.togglePlaying() }
        IconButton { icon: "\uf051"; onClicked: if (root.p?.canGoNext) root.p.next() }
    }
}
