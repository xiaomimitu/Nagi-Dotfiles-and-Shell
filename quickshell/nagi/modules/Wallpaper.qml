import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import qs.services
import qs.widgets
import "overlayfx.js" as Fx

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "nagi-wallpaper"

    // pause decoding when a fullscreen window covers it, or while locked
    readonly property bool covered: Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ?? false
    LiveVideo { anchors.fill: parent; playing: !root.covered && !Ui.locked }
    Canvas {
        id: fx
        property real now: 0
        width: parent.width / 3
        height: parent.height / 3
        scale: 3
        transformOrigin: Item.TopLeft
        renderStrategy: Canvas.Cooperative
        visible: Config.maximal && !root.covered
        onPaint: Fx.draw(Theme.data.overlay || "", getContext("2d"), width, height, now,
                         ((Cava.levels[1] ?? 0) + (Cava.levels[3] ?? 0)) / 2,
                         [Theme.accent.toString(), Theme.accent2.toString(), Theme.foreground.toString()])
        Timer {
            interval: 50; repeat: true
            running: fx.visible && !Ui.locked && Ui.panel !== "logout"
            onTriggered: { fx.now += 0.05; fx.requestPaint(); }
        }
    }
    Particles { anchors.fill: parent; count: 24; visible: Config.maximal && !root.covered; running: visible && !Ui.locked }
    Visualizer {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Theme.barBottom ? 50 : 0 }
        width: parent.width * 0.6
        height: 140
        bars: 48
        gap: 8
        opacity: 0.55
        visible: !root.covered && Cava.levels.length > 0
    }
}
