import QtQuick
import qs.services

Rectangle {
    id: root
    property alias text: label.text
    property bool active: false
    signal clicked()

    implicitWidth: label.implicitWidth + 32
    implicitHeight: 36
    radius: Math.min(Theme.radius, height / 2)
    color: active ? Theme.accent : area.containsMouse ? Theme.alpha(Theme.accent, 0.25) : Theme.card
    scale: area.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 120 } }
    Label { id: label; anchors.centerIn: parent; color: root.active ? Theme.onAccent : Theme.foreground; font.bold: true }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
