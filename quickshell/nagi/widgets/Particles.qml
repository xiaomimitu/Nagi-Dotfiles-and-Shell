import QtQuick
import qs.services

// Drifting shapes that match the theme: leaves, petals, bubbles, hearts, blocks, sparks.
Item {
    id: root
    property bool running: true
    property int count: 36
    readonly property string kind: Theme.data.particles || "sparks"
    readonly property bool rising: kind === "bubbles" || kind === "hearts"
    readonly property var glyphs: ({ leaves: "\uf06c", petals: "\u273f", bubbles: "\u25cb", hearts: "\uf004", blocks: "\u25a0", sparks: "\u2726" })

    Repeater {
        model: root.count
        Text {
            id: bit
            required property int index
            readonly property real seed: Math.random()
            readonly property int life: 7000 + Math.random() * 9000
            property real t: 0
            text: root.glyphs[root.kind] ?? root.glyphs.sparks
            font { family: Theme.icons; pixelSize: 10 + seed * 18 }
            color: index % 2 ? Theme.accent : Theme.accent2
            opacity: 0.25 + seed * 0.5
            x: ((index * 0.618) % 1) * root.width + Math.sin(t * 6.28 * 2 + seed * 6) * 40
            y: {
                const p = (t + seed) % 1;
                return (root.rising ? 1 - p : p) * (root.height + 60) - 30;
            }
            rotation: root.rising ? 0 : t * 720 * (seed - 0.5)
            NumberAnimation on t { from: 0; to: 1; duration: bit.life; loops: Animation.Infinite; running: root.running }
        }
    }
}
