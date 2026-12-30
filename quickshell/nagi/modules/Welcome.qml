import Quickshell
import Quickshell.Io
import QtQuick
import qs.services
import qs.widgets

// First-run setup, also the settings panel.
Popup {
    id: root
    name: "welcome"
    middle: true
    cardWidth: 620
    cardHeight: 460
    property int page: 0
    onOpened: page = 0

    // open by itself on the very first start
    Timer { interval: 1500; running: Config.loaded && !Config.welcomed && !Ui.intro; onTriggered: Ui.panel = "welcome" }

    function done() {
        Config.welcomed = true;
        Config.save();
        Quickshell.execDetached([Theme.bin + "nagi-layout", Config.tiling]);
        Ui.close();
    }

    Item {
        anchors { fill: parent; bottomMargin: 52 }

        Column {
            visible: root.page === 0
            anchors.centerIn: parent
            spacing: 14
            Image { anchors.horizontalCenter: parent.horizontalCenter; width: 120; height: 120; sourceSize: Qt.size(240, 240); cache: false
                    source: root.open ? "file://" + Theme.stateDir + "/logo.png" : "" }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Hi " + Quickshell.env("USER"); font { pixelSize: 40; weight: Font.Black } }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "welcome to nagi. let's set it up."; color: Theme.muted }
        }
        Column {
            visible: root.page === 1
            anchors.fill: parent
            spacing: 14
            Label { text: "Pick a theme"; font { pixelSize: 22; bold: true } }
            Grid {
                columns: 4
                spacing: 10
                Repeater {
                    model: Theme.list
                    TextButton {
                        required property var modelData
                        width: 136; implicitHeight: 70
                        text: modelData.title
                        active: Theme.name === modelData.name
                        onClicked: Theme.apply(modelData.name)
                    }
                }
            }
        }
        Column {
            visible: root.page === 2
            anchors.fill: parent
            spacing: 14
            Label { text: "The bar and windows"; font { pixelSize: 22; bold: true } }
            component Choice: Row {
                id: choice
                property string title
                property var options
                property var value
                signal picked(var v)
                spacing: 8
                Label { width: 170; anchors.verticalCenter: parent.verticalCenter; text: choice.title }
                Repeater {
                    model: choice.options
                    TextButton { required property var modelData; text: modelData[0]; active: choice.value === modelData[1]; onClicked: choice.picked(modelData[1]) }
                }
            }
            Choice { title: "Bar position"; options: [["Theme", ""], ["Top", "top"], ["Bottom", "bottom"]]; value: Config.barPosition; onPicked: v => Config.barPosition = v }
            Choice { title: "Workspaces shown"; options: [["4", 4], ["6", 6], ["8", 8], ["10", 10]]; value: Config.workspaces; onPicked: v => Config.workspaces = v }
            Choice { title: "Clock"; options: [["24h", true], ["12h", false]]; value: Config.clock24; onPicked: v => Config.clock24 = v }
            Choice { title: "Tray icons"; options: [["Show", true], ["Hide", false]]; value: Config.showTray; onPicked: v => Config.showTray = v }
            Choice { title: "CPU and RAM"; options: [["Show", true], ["Hide", false]]; value: Config.showStats; onPicked: v => Config.showStats = v }
            Choice { title: "Window layout"; options: [["Theme", "auto"], ["Tiling", "dwindle"], ["Scrolling", "scrolling"], ["Master", "master"]]; value: Config.tiling; onPicked: v => Config.tiling = v }
        }
        Column {
            visible: root.page === 3
            anchors.centerIn: parent
            spacing: 18
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "All yours"; color: Theme.accent; font { pixelSize: 44; weight: Font.Black } }
            Grid {
                columns: 3
                spacing: 10
                Repeater {
                    model: [["Super + Space", "apps"], ["Super + Return", "terminal"], ["Super + T", "themes"],
                            ["Super + V", "clipboard"], ["Super + Shift + S", "screenshot"], ["Super + Esc", "lock"]]
                    Card {
                        required property var modelData
                        width: 180; height: 58
                        Column {
                            anchors.centerIn: parent
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[0]; font.bold: true }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[1]; color: Theme.muted }
                        }
                    }
                }
            }
        }
        // confetti on the last page
        Repeater {
            model: root.page === 3 && root.open ? 70 : 0
            Rectangle {
                id: bit
                required property int index
                width: 7; height: 12
                color: [Theme.accent, Theme.accent2, Theme.foreground][index % 3]
                x: Math.random() * 580
                rotation: Math.random() * 360
                NumberAnimation on y { from: -40 - Math.random() * 200; to: 460; duration: 1500 + Math.random() * 1800 }
                RotationAnimation on rotation { to: 720; duration: 2600 }
                NumberAnimation on opacity { from: 1; to: 0; duration: 2800 }
            }
        }
    }
    TextButton { anchors.bottom: parent.bottom; visible: root.page > 0; text: "Back"; onClicked: root.page-- }
    TextButton {
        anchors { bottom: parent.bottom; right: parent.right }
        active: true
        text: root.page === 3 ? "Done" : "Next"
        onClicked: root.page === 3 ? root.done() : root.page++
    }
}
