pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// User choices that survive restarts.
Singleton {
    id: root
    property bool loaded: false
    property alias barPosition: adapter.barPosition
    property alias workspaces: adapter.workspaces
    property alias showTray: adapter.showTray
    property alias showStats: adapter.showStats
    property alias clock24: adapter.clock24
    property alias tiling: adapter.tiling
    property alias welcomed: adapter.welcomed
    property alias maximal: adapter.maximal

    function save() { file.writeAdapter(); }

    FileView {
        id: file
        path: Theme.stateDir + "/settings.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.loaded = true
        onAdapterUpdated: writeAdapter()
        onLoadFailed: root.loaded = true
        JsonAdapter {
            id: adapter
            property string barPosition: ""
            property int workspaces: 6
            property bool showTray: true
            property bool showStats: true
            property bool clock24: true
            property string tiling: "auto"
            property bool welcomed: false
            property bool maximal: true
        }
    }
}
