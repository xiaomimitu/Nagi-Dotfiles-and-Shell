import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import qs.services
import qs.widgets

// Every workspace with live window previews.
Popup {
    id: root
    name: "overview"
    middle: true
    readonly property int columns: Config.workspaces > 6 ? 4 : 3
    cardWidth: columns * 310 + 22
    cardHeight: Math.ceil(Config.workspaces / columns) * 200 + 22
    onOpened: Hyprland.refreshToplevels()

    Grid {
        columns: root.columns
        spacing: 10
        Repeater {
            model: Config.workspaces
            Card {
                id: space
                required property int index
                readonly property int number: index + 1
                readonly property var windows: Hyprland.toplevels.values.filter(t => t.workspace?.id === number)
                width: 300; height: 190
                radius: Math.min(Theme.radius, 20)
                border.color: Hyprland.focusedWorkspace?.id === number ? Theme.accent : Theme.border
                border.width: 2

                Label { anchors.centerIn: parent; visible: space.windows.length === 0; text: space.number; font { pixelSize: 40; weight: Font.Black } color: Theme.muted }
                MouseArea {
                    anchors.fill: parent
                    onClicked: { Hyprland.dispatch(`hl.dsp.focus({ workspace = ${space.number} })`); Ui.close(); }
                }
                Grid {
                    anchors.centerIn: parent
                    columns: space.windows.length > 1 ? 2 : 1
                    spacing: 6
                    Repeater {
                        model: space.windows.slice(0, 4)
                        Item {
                            id: thumb
                            required property var modelData
                            width: space.windows.length > 1 ? 138 : 280
                            height: space.windows.length > 2 ? 84 : space.windows.length > 1 ? 130 : 170
                            scale: hit.containsMouse ? 1.06 : 1
                            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                            ScreencopyView {
                                id: view
                                anchors.centerIn: parent
                                constraintSize: Qt.size(parent.width, parent.height)
                                captureSource: root.visible ? thumb.modelData.wayland : null
                                live: root.open
                            }
                            Label { anchors.centerIn: parent; width: parent.width - 8; horizontalAlignment: Text.AlignHCenter
                                    visible: !view.hasContent; text: thumb.modelData.title }
                            MouseArea {
                                id: hit
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: { thumb.modelData.wayland?.activate(); Ui.close(); }
                            }
                        }
                    }
                }
            }
        }
    }
}
