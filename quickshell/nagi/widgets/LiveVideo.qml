import QtQuick
import QtMultimedia
import qs.services

// A looping, muted video that cross-fades when the theme changes.
Item {
    id: root
    property bool playing: true
    property string source: Theme.wallpaper
    property bool useA: true

    onSourceChanged: load()
    Component.onCompleted: load()

    function load() {
        if (!source) return;
        const url = "file://" + source;
        if ((useA ? a : b).source.toString() === url) return;
        useA = !useA;
        (useA ? a : b).source = url;
    }

    // opacity, not visibility: the lock screen keeps this item hidden behind a blur
    component Layer: Item {
        id: layer
        property alias source: player.source
        property bool front: false
        property bool run: true
        anchors.fill: parent
        z: front ? 1 : 0
        opacity: front ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 800 } }
        onOpacityChanged: if (opacity === 0 && !front) player.source = ""
        onRunChanged: run ? player.play() : player.pause()
        VideoOutput { id: out; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }
        MediaPlayer {
            id: player
            videoOutput: out
            loops: MediaPlayer.Infinite
            onSourceChanged: if (layer.run) play()
        }
    }
    Layer { id: a; front: root.useA; run: root.playing }
    Layer { id: b; front: !root.useA; run: root.playing }
}
