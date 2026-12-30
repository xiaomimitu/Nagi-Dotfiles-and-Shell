import QtQuick
import qs.services

Item {
    id: root
    property real value: 0
    property string icon
    signal moved(real v)
    implicitHeight: 34

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Theme.radius, height / 2)
        color: Theme.card
        clip: true
        Rectangle {
            width: Math.max(parent.height, parent.width * Math.min(1, root.value))
            height: parent.height
            radius: parent.radius
            color: Theme.accent
            Behavior on width { NumberAnimation { duration: 90 } }
        }
        Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.icon; color: Theme.onAccent }
    }
    MouseArea {
        anchors.fill: parent
        function set(x) { root.moved(Math.max(0, Math.min(1, x / width))); }
        onPressed: m => set(m.x)
        onPositionChanged: m => set(m.x)
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
