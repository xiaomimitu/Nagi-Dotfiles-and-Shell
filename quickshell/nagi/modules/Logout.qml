import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Effects
import qs.services
import qs.widgets
import "logoutfx.js" as Fx

// Open windows orbit the clock in 3D, fall into it, explode and become the distro logo.
Scope {
    id: root
    property string action: ""
    property real t: 0            // seconds since an action was picked
    property int selected: 0
    readonly property var choices: [
        { icon: "\uf023", name: "lock", key: Qt.Key_L, bye: "" },
        { icon: "\uf186", name: "suspend", key: Qt.Key_S, bye: "" },
        { icon: "\uf08b", name: "logout", key: Qt.Key_E, bye: "see you soon" },
        { icon: "\uf021", name: "reboot", key: Qt.Key_R, bye: "be right back" },
        { icon: "\uf011", name: "poweroff", key: Qt.Key_P, bye: "good night" }
    ]

    function choose(i) {
        if (action) return;
        const a = choices[i].name;
        selected = i;
        if (a === "lock") { Ui.close(); Ui.locked = true; }
        else if (a === "suspend") { Ui.close(); Ui.locked = true; Quickshell.execDetached(["systemctl", "suspend"]); }
        else action = a;
    }
    function commit() {
        const a = action;
        action = ""; t = 0; Ui.close();
        if (a === "logout") Hyprland.dispatch("hl.dsp.exit()");
        else Quickshell.execDetached(["systemctl", a]);
    }

    PanelWindow {
        id: win
        screen: Ui.screen
        visible: Ui.panel === "logout"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.background
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "nagi-logout"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        onVisibleChanged: {
            root.action = ""; root.t = 0; root.selected = 0;
            win.spin = 0; win.enter = 0;
            if (visible) keys.forceActiveFocus();
        }

        property real spin: 0
        property real now: 0
        property real enter: 0        // 0..1 opening animation
        property real since: 0
        property var points: []       // particle targets sampled from the distro logo
        readonly property var cols: [Theme.accent.toString(), Theme.accent2.toString(), Theme.foreground.toString()]
        readonly property real shake: root.t > 1.2 && root.t < 2.4 ? 14 * (1 - Math.abs(root.t - 2.0) / 0.8) : 0

        FrameAnimation {
            running: win.visible
            onTriggered: {
                const dt = Math.min(0.05, frameTime);
                win.now += dt;
                win.enter = Math.min(1, win.enter + dt * 1.6);
                win.spin += dt * (0.22 + root.t * root.t * 2.4);
                if (root.action) root.t += dt;
                win.since += dt;
                if (win.since > 1 / 40) {   // the canvases repaint at most 40 times a second
                    win.since = 0;
                    backFx.requestPaint();
                    frontFx.requestPaint();
                }
                if (root.t > 6.2) root.commit();
            }
        }

        component FxCanvas: Canvas {
            width: parent.width / 2
            height: parent.height / 2
            scale: 2
            transformOrigin: Item.TopLeft
            renderStrategy: Canvas.Cooperative
        }

        // reads the pixels of the distro's own logo file
        Image { id: probe; visible: false; source: Distro.logo; sourceSize.width: 256; onStatusChanged: sampler.requestPaint() }
        Canvas {
            id: sampler
            width: 80; height: 80; opacity: 0
            readonly property string url: Distro.logo
            onUrlChanged: { win.points = []; loadImage(url); }
            Component.onCompleted: loadImage(url)
            onImageLoaded: requestPaint()
            onPaint: {
                if (win.points.length || !isImageLoaded(url) || probe.status !== Image.Ready) return;
                const g = getContext("2d");
                const k = width / Math.max(probe.implicitWidth, probe.implicitHeight);
                const w = probe.implicitWidth * k, h = probe.implicitHeight * k;
                g.clearRect(0, 0, width, height);
                g.drawImage(url, (width - w) / 2, (height - h) / 2, w, h);
                const d = g.getImageData(0, 0, width, height).data, found = [];
                for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
                    const i = (y * width + x) * 4;
                    if (d[i + 3] > 128) found.push({ x: x / width - 0.5, y: y / height - 0.5,
                        c: "rgb(" + (d[i] & 240) + "," + (d[i + 1] & 240) + "," + (d[i + 2] & 240) + ")" });
                }
                const step = Math.max(1, found.length / 1500), kept = [];
                for (let i = 0; i < found.length; i += step) kept.push(found[Math.floor(i)]);
                win.points = kept.sort((a, b) => a.c < b.c ? -1 : 1);
            }
        }

        SystemClock { id: clock; precision: SystemClock.Seconds }
        Item {
            id: keys
            focus: true
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape) { if (root.action) { root.action = ""; root.t = 0; } else Ui.close(); return; }
                if (root.action) return;
                const n = root.choices.length;
                if (e.key === Qt.Key_Left || e.key === Qt.Key_H) root.selected = (root.selected + n - 1) % n;
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) root.selected = (root.selected + 1) % n;
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.choose(root.selected);
                else root.choices.forEach((c, i) => { if (c.key === e.key) root.choose(i); });
            }
        }

        // the live wallpaper, blurred and dimmed
        LiveVideo { id: video; anchors.fill: parent; visible: false; layer.enabled: win.visible; source: win.visible ? Theme.wallpaper : "" }
        MultiEffect {
            anchors.fill: parent
            source: video
            blurEnabled: true
            blur: 0.75 * win.enter
            blurMax: 48
            brightness: -0.25 * win.enter - Math.min(0.6, Math.max(0, root.t - 1.2) * 0.8)
            saturation: 0.3
            autoPaddingEnabled: false
            scale: 1.04 + root.t * 0.04
        }

        MouseArea { anchors.fill: parent; onClicked: if (!root.action) Ui.close() }

        Item {
            id: stage
            width: parent.width
            height: parent.height
            x: win.shake ? (Math.random() - 0.5) * win.shake : 0
            y: win.shake ? (Math.random() - 0.5) * win.shake : 0

            FxCanvas { id: backFx; onPaint: Fx.back(getContext("2d"), width, height, win.now, root.t, win.cols) }

            // window cards on a tilted 3D orbit
            Repeater {
                model: win.visible ? ToplevelManager.toplevels.values.slice(0, 8) : []
                Item {
                    id: orb
                    required property var modelData
                    required property int index
                    readonly property int total: Math.max(1, Math.min(8, ToplevelManager.toplevels.values.length))
                    readonly property real a: win.spin + index * 2 * Math.PI / total
                    readonly property real fall: Math.max(0, Math.min(1, (root.t - 0.2 - index * 0.06) / 1.3))
                    readonly property real reach: (1 - fall * fall) * (2 - Math.pow(1 - Math.pow(1 - win.enter, 3), 1))
                    readonly property real depth: Math.sin(a)
                    width: 280; height: 175
                    x: stage.width / 2 + Math.cos(a) * stage.width * 0.34 * reach - width / 2
                    y: stage.height / 2 + depth * stage.height * 0.17 * reach - height / 2
                    z: depth > 0 ? 2 : 0
                    scale: (0.62 + 0.38 * (depth + 1) / 2) * (1 - fall)
                    opacity: win.enter * (0.55 + 0.45 * (depth + 1) / 2)
                    visible: fall < 1
                    transform: [
                        Rotation { origin.x: 140; origin.y: 87; axis { x: 0; y: 1; z: 0 } angle: -Math.cos(orb.a) * 38 },
                        Rotation { origin.x: 140; origin.y: 87; angle: orb.fall * 420 }
                    ]
                    RectangularShadow { anchors.fill: card; radius: card.radius; blur: 36; spread: 2; color: Theme.alpha(Theme.accent, 0.55) }
                    Rectangle {
                        id: card
                        anchors.fill: parent
                        radius: Theme.radius
                        color: Theme.surface
                        border { color: orb.index % 2 ? Theme.accent2 : Theme.accent; width: 3 }
                        ScreencopyView { anchors.fill: parent; anchors.margins: 6; captureSource: orb.modelData; live: root.t === 0 }
                    }
                }
            }

            Column {
                z: 1
                anchors.centerIn: parent
                spacing: 2
                opacity: Math.max(0, 1 - Math.max(0, root.t - 0.7) * 2) * win.enter
                scale: (0.6 + 0.4 * win.enter) * Math.max(0.2, 1 - root.t * 0.35)
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(clock.date, Config.clock24 ? "HH:mm" : "h:mm ap")
                    color: Theme.foreground
                    style: Text.Outline
                    styleColor: Theme.alpha(Theme.accent, 0.6)
                    font { family: Theme.font; pixelSize: 108; weight: Font.Black }
                }
                Label { anchors.horizontalCenter: parent.horizontalCenter; color: Theme.accent; font { pixelSize: 18; bold: true }
                        text: "bye for now, " + Quickshell.env("USER") + "?" }
            }

            FxCanvas { id: frontFx; z: 3; onPaint: Fx.front(getContext("2d"), width, height, win.now, root.t, win.cols, win.points) }
        }

        // the crisp logo, fading in over its particles
        Item {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) * 0.5
            height: width
            readonly property real solid: Math.max(0, Math.min(1, (root.t - 3.45) * 2))
            readonly property real gone: Math.max(0, Math.min(1, (root.t - 5.35) / 0.4))
            visible: solid > 0
            opacity: solid * (1 - gone)
            scale: Fx.beat(root.t) * (1 - gone)
            Image { id: big; anchors.fill: parent; source: Distro.logo; sourceSize.width: 900; fillMode: Image.PreserveAspectFit; visible: false }
            MultiEffect {
                anchors.fill: big
                source: big
                shadowEnabled: true
                shadowColor: Theme.accent
                shadowBlur: 1
                shadowScale: 1.1
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
                transform: Rotation {
                    origin.x: big.width / 2; origin.y: big.height / 2
                    axis { x: 0; y: 1; z: 0 }
                    angle: Fx.lean(root.t) * 180 / Math.PI
                }
            }
        }

        // the distro's name, one bouncing letter at a time
        Row {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.17 }
            spacing: 6
            opacity: Math.max(0, Math.min(1, (5.6 - root.t) * 3))
            Repeater {
                model: root.action ? Distro.name.toUpperCase().split("") : []
                Text {
                    required property string modelData
                    required property int index
                    readonly property real pop: Math.max(0, Math.min(1, (root.t - 3.3 - index * 0.06) * 4))
                    text: modelData
                    color: index % 2 ? Theme.accent2 : Theme.accent
                    style: Text.Outline
                    styleColor: Theme.foreground
                    opacity: pop
                    scale: pop < 1 ? 2.6 - 1.6 * pop : 1
                    transform: Translate { y: Math.sin(root.t * 8 - index * 0.6) * 9 }
                    font { family: Theme.font; pixelSize: 56; weight: Font.Black }
                }
            }
        }

        // farewell under the logo
        Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.1 }
            text: root.action ? root.choices[root.selected].bye : ""
            color: Theme.foreground
            opacity: Math.max(0, Math.min(1, (root.t - 3.9) * 2, (5.7 - root.t) * 3))
            font { family: Theme.font; pixelSize: 34; weight: Font.Black; letterSpacing: 2 + Math.max(0, root.t - 3.9) * 6 }
        }

        Row {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 80 - Math.min(1, root.t * 2) * 220 }
            spacing: 22
            visible: root.t < 0.6
            opacity: 1 - root.t * 2
            Repeater {
                model: root.choices
                Item {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property bool current: root.selected === index
                    readonly property real pop: Math.max(0, Math.min(1, win.enter * 2 - index * 0.18))
                    width: 92; height: 116
                    opacity: pop
                    transform: Translate { y: (1 - btn.pop) * 70 - (btn.current ? 12 : 0); Behavior on y { NumberAnimation { duration: 140 } } }
                    RectangularShadow {
                        anchors.fill: face; radius: face.radius; blur: 34; spread: 3
                        color: Theme.alpha(Theme.accent, btn.current ? 0.75 : 0)
                        Behavior on color { ColorAnimation { duration: 180 } }
                    }
                    Rectangle {
                        id: face
                        width: 92; height: 92
                        radius: btn.current ? 30 : 46
                        color: btn.current ? Theme.accent : Theme.alpha(Theme.surface, 0.75)
                        border { color: Theme.alpha(Theme.foreground, 0.2); width: 1 }
                        scale: btn.current ? 1.12 : 1
                        Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Icon { anchors.centerIn: parent; text: btn.modelData.icon; font.pixelSize: 34; color: btn.current ? Theme.onAccent : Theme.foreground }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onEntered: root.selected = btn.index; onClicked: root.choose(btn.index) }
                    }
                    Label { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                            text: btn.modelData.name; font.bold: btn.current; color: btn.current ? Theme.accent : Theme.muted }
                }
            }
        }

        Marquee { anchors { left: parent.left; right: parent.right; top: parent.top } visible: Config.maximal; running: win.visible }
        FlowBorder { radius: 0; thickness: root.action ? 14 : 7; period: root.action ? 700 : 3200; running: win.visible }

        // fade to black before the system takes over
        Rectangle { anchors.fill: parent; color: "black"; opacity: Math.max(0, Math.min(1, (root.t - 5.75) * 2.5)) }
    }
}
