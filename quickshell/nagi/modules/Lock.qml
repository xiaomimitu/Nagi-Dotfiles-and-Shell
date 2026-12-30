import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import QtQuick.Effects
import qs.services
import qs.widgets

Scope {
    id: root
    property string password: ""
    property string status: ""
    property bool busy: false

    function submit() {
        if (busy || !password) return;
        busy = true;
        status = "";
        if (!pam.start()) { busy = false; status = "Could not start PAM"; }
    }
    PamContext {
        id: pam
        onPamMessage: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.busy = false;
            root.password = "";
            if (result === PamResult.Success) Ui.locked = false;
            else root.status = "Wrong password";
        }
        onError: e => { root.busy = false; root.status = PamError.toString(e); }
    }

    WlSessionLock {
        locked: Ui.locked
        WlSessionLockSurface {
            color: Theme.background

            LiveVideo { id: video; anchors.fill: parent; visible: false; layer.enabled: true }
            MultiEffect {
                anchors.fill: video
                source: video
                blurEnabled: true
                blur: 1
                blurMax: 56
                brightness: -0.05
                saturation: 0.15
                autoPaddingEnabled: false
            }

            Particles { anchors.fill: parent; running: Ui.locked }

            Marquee { anchors { left: parent.left; right: parent.right; top: parent.top } visible: Config.maximal; running: Ui.locked }
            Marquee { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } visible: Config.maximal; running: Ui.locked; reverse: true }

            // shockwave on every key press
            Rectangle {
                id: wave
                property real p: 1
                anchors.centerIn: parent
                width: 100 + p * parent.width * 0.7; height: width; radius: width / 2
                color: "transparent"
                border { width: 6 * (1 - p) + 1; color: root.status ? Theme.error : Theme.accent }
                opacity: Config.maximal ? (1 - p) * 0.8 : 0
                NumberAnimation on p { id: ripple; running: false; from: 0; to: 1; duration: 600; easing.type: Easing.OutCubic }
                Connections {
                    target: root
                    function onPasswordChanged() { if (root.password) { ripple.restart(); halo.hit(); } }
                    function onStatusChanged() { if (root.status) { ripple.restart(); flash.restart(); } }
                }
            }
            Rectangle {
                anchors.fill: parent
                color: Theme.error
                opacity: 0
                NumberAnimation on opacity { id: flash; running: false; from: 0.4; to: 0; duration: 500 }
            }

            Column {
                anchors.centerIn: parent
                spacing: 18
                NumberAnimation on opacity { from: 0; to: 1; duration: 500 }
                NumberAnimation on scale { from: 1.15; to: 1; duration: 700; easing.type: Easing.OutQuint }

                LogoHalo {
                    id: halo
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: Math.min(250, parent.parent.height * 0.23)
                    running: Ui.locked
                    visible: Config.maximal
                }
                BigClock { anchors.horizontalCenter: parent.horizontalCenter }
                Card {
                    id: field
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.password ? 300 : 56
                    height: 56
                    radius: 28
                    FlowBorder { radius: 28; thickness: 3; period: root.busy ? 700 : 2600; running: Ui.locked }
                    Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
                    Icon { anchors.centerIn: parent; visible: !root.password; text: "\uf023"; font.pixelSize: 20; color: Theme.accent }
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Repeater {
                            model: Math.min(root.password.length, 18)
                            Rectangle { width: 9; height: 9; radius: 5; color: Theme.accent
                                        NumberAnimation on scale { from: 0; to: 1; duration: 200; easing.type: Easing.OutBack } }
                        }
                    }
                    SequentialAnimation on anchors.horizontalCenterOffset {
                        running: root.status !== ""
                        NumberAnimation { to: -16; duration: 50 }
                        NumberAnimation { to: 16; duration: 80 }
                        NumberAnimation { to: -8; duration: 70 }
                        NumberAnimation { to: 0; duration: 60 }
                    }
                }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.busy ? "Checking..." : root.status; color: Theme.error; height: 16 }
                MediaPill { anchors.horizontalCenter: parent.horizontalCenter; visible: Media.player !== null }
                Visualizer { anchors.horizontalCenter: parent.horizontalCenter; width: 420; height: 46; visible: Cava.levels.length > 0 }
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 6
                    Repeater {
                        model: Notifs.all.slice(-3).reverse()
                        // only the app name: message text stays private on a locked screen
                        Card {
                            required property var modelData
                            width: 420; height: 40; radius: Math.min(Theme.radius, 20)
                            Label { anchors.centerIn: parent; text: "\u25cf  " + modelData.appName }
                        }
                    }
                }
            }
            Item {
                anchors.fill: parent
                focus: true
                Keys.onPressed: e => {
                    if (root.busy) return;
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.submit();
                    else if (e.key === Qt.Key_Backspace) root.password = e.modifiers & Qt.ControlModifier ? "" : root.password.slice(0, -1);
                    else if (e.key === Qt.Key_Escape) root.password = "";
                    else if (e.text && e.text.charCodeAt(0) >= 32) { root.password += e.text; root.status = ""; }
                }
            }
        }
    }
}
