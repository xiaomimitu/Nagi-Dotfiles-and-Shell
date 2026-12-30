import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import qs.services
import qs.widgets

PanelWindow {
    id: root
    anchors { top: !Theme.barBottom; bottom: Theme.barBottom; left: true; right: true }
    implicitHeight: 42
    color: "transparent"
    WlrLayershell.namespace: "nagi-bar"

    // no moving borders behind a fullscreen window
    readonly property bool covered: Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ?? false

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    component Island: Rectangle {
        default property alias items: row.data
        height: 32
        width: row.implicitWidth + 20
        radius: Math.min(Theme.radius, 16)
        color: Theme.barStyle === "islands" ? Theme.panel : "transparent"
        border { color: Theme.border; width: Theme.barStyle === "islands" ? Theme.borderWidth : 0 }
        Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
        FlowBorder { visible: Config.maximal && Theme.barStyle === "islands"; radius: parent.radius }
        Row { id: row; anchors.centerIn: parent; spacing: 8 }
    }
    component Tap: MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
    }

    // the dock and full styles share one background behind all the pieces
    Rectangle {
        id: strip
        anchors.centerIn: parent
        width: Theme.barStyle === "dock" ? Math.min(parent.width - 2 * Theme.gap, Math.max(980, parent.width * 0.64)) : parent.width
        height: Theme.barStyle === "full" ? parent.height : 36
        radius: Theme.barStyle === "full" ? 0 : Math.min(Theme.radius, 18)
        color: Theme.barStyle === "islands" ? "transparent" : Theme.panel
        border { color: Theme.border; width: Theme.barStyle === "islands" ? 0 : Theme.borderWidth }
        Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        FlowBorder { visible: Config.maximal && Theme.barStyle !== "islands"; radius: strip.radius; period: 5000; running: !root.covered }
    }
    Visualizer {
        anchors { horizontalCenter: strip.horizontalCenter; bottom: strip.bottom }
        width: strip.width * 0.96
        height: 30
        bars: 64
        opacity: 0.25
        visible: Config.maximal && Cava.levels.length > 0
    }

    Island {
        anchors { left: strip.left; leftMargin: Theme.gap; verticalCenter: parent.verticalCenter }
        Item {
            width: 24; height: 24
            Image {
                id: distroLogo
                anchors.fill: parent
                source: Distro.logo
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                rotation: logoTap.containsMouse ? 360 : 0
                scale: logoTap.containsMouse ? 1.25 : 1
                Behavior on rotation { NumberAnimation { duration: 600; easing.type: Easing.OutBack } }
                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
            }
            Tap { id: logoTap; hoverEnabled: true; onClicked: Ui.toggle("launcher") }
        }
        Item {
            width: time.implicitWidth; height: 24
            Label { id: time; anchors.centerIn: parent; font.bold: true
                    text: Qt.formatDateTime(clock.date, (Config.clock24 ? "HH:mm" : "h:mm ap") + "  ddd d MMM") }
            Tap { onClicked: Ui.toggle("notifications") }
        }
        Icon {
            visible: Notifs.all.length > 0
            height: 24; text: "\uf0f3 " + Notifs.all.length; color: Theme.accent
        }
    }

    // title of the focused window, when maximal mode is on and there is room
    Label {
        anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: parent.width * 0.24 }
        width: parent.width * 0.16
        visible: Config.maximal && parent.width >= 1600 && text !== ""
        text: ToplevelManager.activeToplevel?.title ?? ""
        color: Theme.accent
        font.bold: true
    }

    // clickable workspace indicators
    Island {
        anchors.centerIn: parent
        Repeater {
            model: Config.workspaces
            Rectangle {
                id: dot
                required property int index
                readonly property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1) ?? null
                readonly property bool focused: Hyprland.focusedWorkspace?.id === index + 1
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool numbers: Theme.indicator === "numbers"
                width: numbers ? (focused ? 34 : 20) : Theme.indicator === "squares" ? (focused ? 18 : 12) : (focused ? 30 : 11)
                height: numbers ? 20 : Theme.indicator === "squares" ? width : 11
                radius: Theme.indicator === "squares" ? 2 : Math.min(Theme.radius, height / 2)
                color: focused ? Theme.accent : ws ? Theme.foreground : Theme.alpha(Theme.foreground, 0.3)
                Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
                Behavior on color { ColorAnimation { duration: 200 } }
                SequentialAnimation on scale {
                    running: dot.focused && Config.maximal && !root.covered
                    loops: Animation.Infinite
                    onRunningChanged: if (!running) dot.scale = 1
                    NumberAnimation { to: 1.22; duration: 600; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 600; easing.type: Easing.InOutSine }
                }
                Label {
                    anchors.centerIn: parent
                    visible: dot.numbers
                    text: dot.index + 1
                    color: dot.focused ? Theme.onAccent : Theme.background
                    font { pixelSize: 11; bold: true }
                }
                Tap {
                    anchors.margins: -5
                    onClicked: dot.ws ? dot.ws.activate() : Hyprland.dispatch(`hl.dsp.focus({ workspace = ${dot.index + 1} })`)
                }
            }
        }
    }

    Row {
        anchors { right: strip.right; rightMargin: Theme.gap; verticalCenter: parent.verticalCenter }
        spacing: 8

        Island {
            visible: Config.showTray && SystemTray.items.values.length > 0
            Repeater {
                model: SystemTray.items.values
                Item {
                    required property var modelData
                    width: 18; height: 18
                    IconImage { anchors.fill: parent; source: parent.modelData.icon }
                    Tap { onClicked: parent.modelData.activate() }
                }
            }
        }
        Island {
            visible: Media.player !== null
            Item {
                width: song.width + 46; height: 24
                Visualizer { anchors.right: parent.right; y: 5; width: 38; height: 14; bars: 8; gap: 2 }
                Label { id: song; anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 200); text: "\u266b " + (Media.player?.trackTitle ?? "") }
                Tap { onClicked: Ui.toggle("media") }
            }
        }
        Island {
            visible: Config.showStats
            Label { id: stats; height: 24; verticalAlignment: Text.AlignVCenter; color: Theme.muted }
        }
        Island {
            Icon { height: 24; text: Pipewire.defaultAudioSink?.audio?.muted ? "\uf026" : "\uf028" }
            Label { height: 24; verticalAlignment: Text.AlignVCenter; text: Math.round((Pipewire.defaultAudioSink?.audio?.volume ?? 0) * 100) + "%" }
            Icon { height: 24; text: "\uf1eb" }
            Label {
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                height: 24; verticalAlignment: Text.AlignVCenter
                text: Math.round((UPower.displayDevice?.percentage ?? 0) * 100) + "%"
            }
            Item {
                width: 22; height: 24
                Icon { anchors.fill: parent; text: "\uf013"; color: Theme.accent }
                Tap { onClicked: Ui.toggle("control") }
            }
        }
    }

    Process {
        id: statProc
        command: ["sh", "-c", "read _ a b c d e _ < /proc/stat; sleep 1; read _ f g h i j _ < /proc/stat; awk '/MemTotal/{t=$2}/MemAvailable/{v=$2}END{printf \"%d\", (t-v)*100/t}' /proc/meminfo; echo \" $(( 100 * ((f+g+h)-(a+b+c)) / ((f+g+h+i+j)-(a+b+c+d+e) + 1) ))\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(" ");
                stats.text = "cpu " + p[1] + "%  ram " + p[0] + "%";
            }
        }
    }
    Timer { interval: 3000; running: Config.showStats; repeat: true; triggeredOnStart: true; onTriggered: statProc.running = true }
}
