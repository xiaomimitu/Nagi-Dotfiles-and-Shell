pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// The distro this PC runs, and its own logo file (nagi's logo if it ships none).
Singleton {
    id: root
    property string id: "linux"
    property string name: "Linux"
    property string icon: ""
    readonly property string logo: "file://" + (icon || Theme.stateDir + "/logo.png")

    Process {
        running: true
        command: [Theme.bin + "nagi-distro"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const d = JSON.parse(text); root.id = d.id; root.name = d.name; root.icon = d.icon; }
                catch (e) { console.warn("distro:", e); }
            }
        }
    }
}
