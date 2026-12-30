import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.services
import qs.widgets

PanelWindow {
    screen: Ui.screen
    visible: Notifs.popups.length > 0 && !Ui.locked && !Ui.shooting
    anchors { top: !Theme.barBottom; bottom: Theme.barBottom; right: true }
    margins { top: 8; bottom: 8; right: Theme.gap }
    implicitWidth: 360
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "nagi-popup"

    Column {
        id: column
        spacing: 8
        Repeater {
            model: Notifs.popups
            NotificationCard {
                id: toast
                required property var modelData
                n: modelData
                onCloseClicked: n.dismiss()
                Component.onCompleted: slide.start()
                NumberAnimation { id: slide; target: toast; property: "x"; from: 380; to: 0; duration: Theme.duration; easing.type: Theme.easing }
                Timer {
                    interval: toast.n?.expireTimeout > 0 ? toast.n.expireTimeout * 1000 : 6000
                    running: toast.n?.urgency !== 2
                    onTriggered: Notifs.hidePopup(toast.n)
                }
            }
        }
    }
}
