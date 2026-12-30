import QtQuick
import qs.services

Rectangle {
    id: root
    property alias icon: glyph.text
    property bool active: false
    property int size: 32
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: Math.min(Theme.radius, size / 2)
    color: active ? Theme.accent : area.containsMouse ? Theme.alpha(Theme.accent, 0.25) : Theme.card
    scale: area.pressed ? 0.88 : area.containsMouse ? 1.08 : 1
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
    Behavior on color { ColorAnimation { duration: 160 } }

    Icon { id: glyph; anchors.centerIn: parent; color: root.active ? Theme.onAccent : Theme.foreground; font.pixelSize: root.size * 0.42 }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
