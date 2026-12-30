import QtQuick
import qs.services
import qs.widgets

Popup {
    name: "notifications"
    align: "left"
    cardWidth: 394
    cardHeight: 540

    Label { id: title; text: "Notifications"; font { pixelSize: 18; bold: true } }
    TextButton { anchors { right: parent.right; verticalCenter: title.verticalCenter } implicitHeight: 30; text: "Clear all"; onClicked: Notifs.clear() }
    ListView {
        anchors { top: title.bottom; topMargin: 14; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        spacing: 8
        model: Notifs.all.slice().reverse()
        delegate: NotificationCard {
            required property var modelData
            n: modelData
            width: ListView.view.width
            color: Theme.card
            onCloseClicked: n.dismiss()
        }
    }
    Label { anchors.centerIn: parent; visible: Notifs.all.length === 0; text: "All caught up"; color: Theme.muted }
}
