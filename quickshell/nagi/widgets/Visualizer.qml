import QtQuick
import qs.services

Item {
    id: root
    property int bars: 32
    property real gap: 3
    implicitWidth: 200
    implicitHeight: 24

    Repeater {
        model: root.bars
        Rectangle {
            required property int index
            readonly property real level: Cava.levels[Math.floor(index * 32 / root.bars)] ?? 0
            width: Math.max(1, (root.width - root.gap * (root.bars - 1)) / root.bars)
            height: Math.max(2, root.height * level)
            x: index * (width + root.gap)
            y: root.height - height
            radius: width / 2
            color: index % 2 ? Theme.accent : Theme.accent2
            Behavior on height { NumberAnimation { duration: 70 } }
        }
    }
}
