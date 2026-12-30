import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.services
import qs.widgets

// grim freezes the screen, you drag a region, then draw on it.
Scope {
    id: root
    readonly property string shot: Quickshell.env("XDG_RUNTIME_DIR") + "/nagi-shot.png"
    property bool ready: false
    property bool editing: false
    property rect area
    property string tool: "pen"
    property color ink: Theme.accent
    property var strokes: []
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/Pictures/Screenshots"])

    function finish() { ready = false; editing = false; strokes = []; Ui.shooting = false; }

    Connections {
        target: Ui
        function onShootingChanged() { if (Ui.shooting) delay.start(); }
    }
    // give open panels time to disappear before the capture
    Timer { id: delay; interval: 350; onTriggered: grab.running = true }
    Process {
        id: grab
        command: ["grim", "-o", Ui.screen.name, root.shot]
        onExited: code => { if (code === 0) root.ready = true; else root.finish(); }
    }

    PanelWindow {
        id: win
        screen: Ui.screen
        visible: root.ready
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "black"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "nagi-shot"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        function export_(save) {
            const scale = frozen.sourceSize.width / win.width;
            canvasBox.grabToImage(result => {
                const dir = Quickshell.env("HOME") + "/Pictures/Screenshots";
                const file = save ? dir + "/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + ".png" : root.shot;
                if (!result.saveToFile(file)) { console.warn("could not save", file); return; }
                if (save) Quickshell.execDetached(["notify-send", "-a", "nagi", "-i", file, "Screenshot saved", file]);
                else Quickshell.execDetached(["sh", "-c", "wl-copy -t image/png < \"$1\" && notify-send -a nagi 'Copied to clipboard'", "sh", file]);
                root.finish();
            }, Qt.size(root.area.width * scale, root.area.height * scale));
        }

        Image {
            id: frozen
            anchors.fill: parent
            cache: false
            source: root.ready ? "file://" + root.shot : ""
        }
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.45 }

        FocusScope {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.finish()
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Z && (e.modifiers & Qt.ControlModifier)) { root.strokes = root.strokes.slice(0, -1); ink.requestPaint(); }
                if (root.editing && e.key === Qt.Key_C) win.export_(false);
                if (root.editing && e.key === Qt.Key_S) win.export_(true);
            }

            // 1: select a region
            MouseArea {
                anchors.fill: parent
                enabled: !root.editing
                cursorShape: Qt.CrossCursor
                property point start
                onPressed: m => { start = Qt.point(m.x, m.y); root.area = Qt.rect(m.x, m.y, 0, 0); }
                onPositionChanged: m => root.area = Qt.rect(Math.min(start.x, m.x), Math.min(start.y, m.y), Math.abs(m.x - start.x), Math.abs(m.y - start.y))
                onReleased: {
                    if (root.area.width < 8 || root.area.height < 8) root.area = Qt.rect(0, 0, win.width, win.height);
                    root.editing = true;
                    ink.requestPaint();
                }
            }

            // 2: annotate
            Item {
                id: canvasBox
                x: root.area.x; y: root.area.y
                width: root.area.width; height: root.area.height
                clip: true
                Image { x: -root.area.x; y: -root.area.y; width: win.width; height: win.height; cache: false; source: frozen.source }
                Canvas {
                    id: ink
                    anchors.fill: parent
                    property var current: null
                    function draw(g, s) {
                        const a = s.points[0], b = s.points[s.points.length - 1];
                        g.strokeStyle = s.color; g.fillStyle = s.color; g.lineWidth = 4; g.lineCap = "round"; g.lineJoin = "round";
                        g.beginPath();
                        if (s.tool === "pen") {
                            g.moveTo(a.x, a.y);
                            s.points.forEach(p => g.lineTo(p.x, p.y));
                        } else if (s.tool === "rect") {
                            g.rect(a.x, a.y, b.x - a.x, b.y - a.y);
                        } else if (s.tool === "circle") {
                            g.ellipse(Math.min(a.x, b.x), Math.min(a.y, b.y), Math.abs(b.x - a.x), Math.abs(b.y - a.y));
                        } else {
                            const h = Math.atan2(b.y - a.y, b.x - a.x);
                            g.moveTo(a.x, a.y); g.lineTo(b.x, b.y);
                            g.moveTo(b.x - 18 * Math.cos(h - 0.5), b.y - 18 * Math.sin(h - 0.5));
                            g.lineTo(b.x, b.y);
                            g.lineTo(b.x - 18 * Math.cos(h + 0.5), b.y - 18 * Math.sin(h + 0.5));
                        }
                        g.stroke();
                    }
                    onPaint: {
                        const g = getContext("2d");
                        g.reset();
                        root.strokes.forEach(s => draw(g, s));
                        if (current) draw(g, current);
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.editing
                        onPressed: m => ink.current = { tool: root.tool, color: root.ink.toString(), points: [Qt.point(m.x, m.y)] }
                        onPositionChanged: m => { ink.current.points.push(Qt.point(m.x, m.y)); ink.requestPaint(); }
                        onReleased: { if (ink.current.points.length > 1) root.strokes = [...root.strokes, ink.current]; ink.current = null; ink.requestPaint(); }
                    }
                }
            }
            Rectangle {
                x: root.area.x - 2; y: root.area.y - 2; width: root.area.width + 4; height: root.area.height + 4
                color: "transparent"; border { color: Theme.accent; width: 2 }
                visible: root.area.width > 0
            }
            Card {
                visible: root.editing
                color: Theme.panel
                width: tools.implicitWidth + 20; height: 52
                x: Math.max(8, Math.min(win.width - width - 8, root.area.x + root.area.width / 2 - width / 2))
                y: root.area.y + root.area.height + 64 < win.height ? root.area.y + root.area.height + 10 : win.height - 62
                Row {
                    id: tools
                    anchors.centerIn: parent
                    spacing: 6
                    Repeater {
                        model: [["pen", "\uf040"], ["arrow", "\uf178"], ["rect", "\uf096"], ["circle", "\uf10c"]]
                        IconButton {
                            required property var modelData
                            icon: modelData[1]
                            active: root.tool === modelData[0]
                            onClicked: root.tool = modelData[0]
                        }
                    }
                    Repeater {
                        model: [Theme.accent, Theme.accent2, "#ff3344", "#ffffff", "#111111"]
                        Rectangle {
                            required property var modelData
                            width: 22; height: 22; radius: 11; y: 5
                            color: modelData
                            border { color: Qt.colorEqual(root.ink, modelData) ? Theme.foreground : "transparent"; width: 3 }
                            MouseArea { anchors.fill: parent; onClicked: root.ink = parent.modelData }
                        }
                    }
                    IconButton { icon: "\uf0e2"; onClicked: { root.strokes = root.strokes.slice(0, -1); ink.requestPaint(); } }
                    IconButton { icon: "\uf0c7"; onClicked: win.export_(true) }
                    IconButton { icon: "\uf0c5"; active: true; onClicked: win.export_(false) }
                    IconButton { icon: "\uf00d"; onClicked: root.finish() }
                }
            }
        }
    }
}
