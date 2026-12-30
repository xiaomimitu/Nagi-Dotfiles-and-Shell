import QtQuick
import qs.services
import qs.widgets

// Super + / : every keybind on one card.
Popup {
    id: root
    name: "keys"
    middle: true
    cardWidth: 700
    cardHeight: 485

    readonly property var keys: [
        ["Super + Return", "terminal"], ["Super + `", "drop-down terminal"],
        ["Super + Space", "apps"], ["Super + Tab", "overview"],
        ["Alt + Tab", "next window"], ["Super + Q", "close window"],
        ["Super + F", "fullscreen"], ["Super + Shift + F", "maximize"],
        ["Super + Shift + Space", "float"], ["Super + Y", "switch layout"],
        ["Super + H J K L", "move focus"], ["Super + Shift + H J K L", "move window"],
        ["Super + Ctrl + H J K L", "resize window"], ["Super + 1..0", "workspaces"],
        ["Super + T", "themes"], ["Super + C", "control center"],
        ["Super + N", "notifications"], ["Super + V", "clipboard"],
        ["Super + M", "media"], ["Super + ,", "settings"],
        ["Super + Shift + S", "screenshot"], ["Super + Esc", "lock"],
        ["Super + Shift + E", "logout screen"], ["Super + /", "this list"],
        ["Super + I", "fireworks intro"], ["Super + Shift + R", "restart the shell"]
    ]

    Grid {
        anchors.fill: parent
        columns: 2
        columnSpacing: 10
        rowSpacing: 5
        Repeater {
            model: root.keys
            Card {
                required property var modelData
                width: 329; height: 30
                radius: Math.min(Theme.radius, 10)
                Label { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData[0]; color: Theme.accent; font.bold: true }
                Label { anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } text: modelData[1] }
            }
        }
    }
}
