pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Audio spectrum from cava. Runs only while something is playing.
Singleton {
    id: root
    property var levels: []
    readonly property bool active: Media.player?.isPlaying ?? false
    onActiveChanged: if (!active) levels = []

    Process {
        running: root.active
        command: ["sh", "-c", "command -v cava >/dev/null || exit 0; f=\"${XDG_RUNTIME_DIR:-/tmp}/nagi-cava\"; printf '[general]\\nbars=32\\nframerate=30\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\n' > \"$f\"; exec cava -p \"$f\""]
        stdout: SplitParser {
            onRead: line => root.levels = line.split(";").slice(0, 32).map(v => Number(v) / 100)
        }
    }
}
