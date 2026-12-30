import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.services

Rectangle {
    id: root
    required property var n
    signal closeClicked()
    implicitWidth: 360
    implicitHeight: col.implicitHeight + 24
    radius: Math.min(Theme.radius, 22)
    color: Theme.panel
    border { color: n?.urgency === 2 ? Theme.error : Theme.border; width: Theme.borderWidth }

    FlowBorder { radius: root.radius; thickness: 2; period: 1800 }

    ClippingRectangle {
        x: 12; y: 12; width: 40; height: 40; radius: 20
        color: Theme.card
        Image { id: img; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(80, 80)
                source: root.n?.image || (root.n?.appIcon ? Quickshell.iconPath(root.n.appIcon, true) : "") }
        Icon { anchors.centerIn: parent; text: "\uf0f3"; visible: img.status !== Image.Ready; color: Theme.accent }
    }
    Column {
        id: col
        x: 64; y: 12
        width: parent.width - 100
        spacing: 3
        Label { width: parent.width; text: root.n?.appName ?? ""; color: Theme.muted; font.pixelSize: 11 }
        Label { width: parent.width; text: root.n?.summary ?? ""; font.bold: true }
        Label { width: parent.width; text: (root.n?.body ?? "").replace(/<[^>]*>/g, ""); wrapMode: Text.Wrap; maximumLineCount: 4; visible: text !== "" }
        Row {
            spacing: 6
            Repeater {
                model: root.n?.actions ?? []
                TextButton { required property var modelData; implicitHeight: 28; text: modelData.text; onClicked: modelData.invoke() }
            }
        }
    }
    IconButton { anchors { right: parent.right; top: parent.top; margins: 8 } size: 24; icon: "\uf00d"; onClicked: root.closeClicked() }
}
