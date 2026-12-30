import QtQuick
import QtQuick.Effects
import qs.services

// The distro logo inside spinning arcs and a circular audio spectrum.
Item {
    id: root
    property real size: 220
    property bool running: true
    property real beat: 0          // bump to 1 to make it jump
    property real spin: 0
    implicitWidth: size
    implicitHeight: size
    NumberAnimation on spin { from: 0; to: 360; duration: 9000; loops: Animation.Infinite; running: root.running }
    NumberAnimation { id: jump; target: root; property: "beat"; from: 1; to: 0; duration: 300; easing.type: Easing.OutQuad }
    function hit() { jump.restart(); }

    Repeater {
        model: Config.maximal ? 64 : 0
        Item {
            required property int index
            readonly property real level: Cava.levels[index < 32 ? index : 63 - index] ?? 0
            anchors.fill: parent
            rotation: index * 360 / 64
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 4; radius: 2
                height: 5 + parent.level * root.size * 0.22
                y: -height + root.size * 0.03
                color: parent.index % 2 ? Theme.accent : Theme.accent2
                Behavior on height { NumberAnimation { duration: 80 } }
            }
        }
    }
    Repeater {
        model: 3
        FlowBorder {
            required property int index
            anchors.fill: undefined
            anchors.centerIn: parent
            width: root.size * (0.94 - index * 0.11); height: width
            radius: width / 2
            thickness: 4 - index
            period: 2200 + index * 1400
            running: root.running
        }
    }
    Image {
        id: logo
        anchors.centerIn: parent
        width: root.size * 0.5; height: width
        source: Distro.logo
        sourceSize: Qt.size(512, 512)
        fillMode: Image.PreserveAspectFit
        visible: false
    }
    MultiEffect {
        anchors.fill: logo
        source: logo
        shadowEnabled: true
        shadowColor: Theme.accent
        shadowBlur: 1
        shadowScale: 1.08
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        scale: 1 + root.beat * 0.12 + (Cava.levels[2] ?? 0) * 0.12
        rotation: Math.sin(root.spin * Math.PI / 45) * 4
    }
}
