pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Everything visual comes from ~/.local/state/nagi/theme.json, written by nagi-theme.
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/nagi"
    readonly property string bin: home + "/.local/bin/"

    property var data: ({})
    property var list: []
    readonly property var c: data.colors || ({})

    property color background: c.background || "#1d1511"
    property color surface: c.surface || "#32231b"
    property color foreground: c.foreground || "#f1e9e4"
    property color muted: c.muted || "#bba89c"
    property color accent: c.accent || "#f49f71"
    property color accent2: c.accent2 || "#e2ea86"
    property color onAccent: c.onAccent || "#1d1511"
    property color error: c.error || "#ff7b7b"

    Behavior on background { ColorAnimation { duration: 600 } }
    Behavior on surface { ColorAnimation { duration: 600 } }
    Behavior on foreground { ColorAnimation { duration: 600 } }
    Behavior on muted { ColorAnimation { duration: 600 } }
    Behavior on accent { ColorAnimation { duration: 600 } }
    Behavior on accent2 { ColorAnimation { duration: 600 } }

    readonly property string name: data.name || "momiji"
    readonly property string wallpaper: data.wallpaperPath || ""
    readonly property int radius: data.radius ?? 18
    readonly property int gap: data.gap ?? 12
    readonly property string style: data.style || "glass"
    readonly property string barStyle: data.barStyle || "islands"
    readonly property string indicator: data.indicator || "pills"
    readonly property string font: data.font || "Inter"
    readonly property string icons: "JetBrainsMono Nerd Font"
    readonly property bool barBottom: (Config.barPosition || data.barPosition) === "bottom"

    readonly property color panel: alpha(background, style === "solid" ? 0.97 : style === "outline" ? 0.82 : 0.62)
    readonly property color card: alpha(surface, style === "solid" ? 1 : 0.6)
    readonly property color border: style === "outline" ? accent : alpha(foreground, 0.14)
    readonly property int borderWidth: style === "outline" ? 2 : 1

    readonly property int duration: data.motion === "snap" ? 180 : data.motion === "float" ? 520 : 360
    readonly property int easing: data.motion === "snap" ? Easing.OutCubic : data.motion === "float" ? Easing.OutQuint : Easing.OutBack

    function alpha(col, a) { return Qt.rgba(col.r, col.g, col.b, a); }
    function apply(n) { Quickshell.execDetached([bin + "nagi-theme", n]); }

    FileView {
        path: root.stateDir + "/theme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { root.data = JSON.parse(text()); } catch (e) { console.warn("theme.json:", e); } }
    }
    Process {
        running: true
        command: [root.bin + "nagi-theme", "--list"]
        stdout: StdioCollector {
            onStreamFinished: { try { root.list = JSON.parse(text); } catch (e) { console.warn("theme list:", e); } }
        }
    }
}
