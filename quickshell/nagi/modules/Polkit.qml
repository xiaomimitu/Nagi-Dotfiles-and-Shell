import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import QtQuick
import qs.services
import qs.widgets

Scope {
    PolkitAgent { id: agent }

    PanelWindow {
        screen: Ui.screen
        visible: agent.isActive
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.alpha(Theme.background, 0.55)
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "nagi-dialog"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        onVisibleChanged: if (visible) { input.text = ""; input.forceActiveFocus(); }

        Card {
            anchors.centerIn: parent
            width: 420
            height: col.implicitHeight + 48
            radius: Theme.radius
            color: Theme.panel
            Column {
                id: col
                anchors.centerIn: parent
                width: parent.width - 48
                spacing: 14
                Icon { width: parent.width; text: "\uf023"; font.pixelSize: 34; color: Theme.accent }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: agent.flow?.message ?? ""; font.bold: true }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: Theme.muted; text: agent.flow?.actionId ?? ""; font.pixelSize: 11 }
                Card {
                    width: parent.width; height: 42
                    TextInput {
                        id: input
                        anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: agent.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        color: Theme.foreground
                        clip: true
                        onAccepted: { if (agent.flow?.isResponseRequired) { agent.flow.submit(text); text = ""; } }
                        Keys.onEscapePressed: agent.flow?.cancelAuthenticationRequest()
                    }
                }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
                        text: agent.flow?.failed ? "Wrong password, try again" : agent.flow?.supplementaryMessage ?? ""
                        color: agent.flow?.failed || agent.flow?.supplementaryIsError ? Theme.error : Theme.muted }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    TextButton { text: "Cancel"; onClicked: agent.flow?.cancelAuthenticationRequest() }
                    TextButton { text: "Allow"; active: true; onClicked: input.accepted() }
                }
            }
        }
    }
}
