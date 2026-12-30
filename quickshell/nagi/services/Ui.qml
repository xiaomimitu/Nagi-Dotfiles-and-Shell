pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

// Which panel is open. Keybinds reach this through `qs -c nagi ipc call nagi ...`.
Singleton {
    id: root
    property string panel: ""
    property bool locked: false
    property bool shooting: false
    property bool intro: false
    signal replayIntro()
    readonly property var screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

    function toggle(name) { panel = panel === name ? "" : name; }
    function close() { panel = ""; }

    IpcHandler {
        target: "nagi"
        function toggle(name: string): void { if (!root.locked) root.toggle(name); }
        function intro(): void { if (!root.locked) { root.panel = ""; root.replayIntro(); } }
        function lock(): void { root.panel = ""; root.locked = true; }
        function screenshot(): void { if (!root.locked) { root.panel = ""; root.shooting = true; } }
    }
}
