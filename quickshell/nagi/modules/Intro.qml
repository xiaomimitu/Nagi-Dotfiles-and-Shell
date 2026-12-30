import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.services
import qs.widgets
import "introfx.js" as Fx

// Login show: fireworks, hello, and a random fact. Enter skips it.
PanelWindow {
    id: root
    property real t: 0
    property real since: 0
    property int fact: 0
    property string host: "friend"
    readonly property real length: 16

    readonly property var facts: [
        "Octopuses have three hearts.",
        "A day on Venus is longer than its year.",
        "Bananas are berries, botanically speaking.",
        "Sharks have been around longer than trees.",
        "Sunlight takes about eight minutes to reach Earth.",
        "Wombats produce cube-shaped droppings.",
        "A group of flamingos is called a flamboyance.",
        "Cleopatra lived closer to the Moon landing than to the building of the Great Pyramid.",
        "Teaching at Oxford began before the Aztecs founded Tenochtitlan.",
        "The Eiffel Tower grows a little taller in summer.",
        "Jellyfish have existed for more than 500 million years.",
        "Neptune finished its first orbit since its discovery in 2011.",
        "Linus Torvalds announced Linux in 1991.",
        "Git was created in 2005 to manage the Linux kernel.",
        "In 1947 engineers taped a moth into a logbook: an actual computer bug.",
        "Koi can live for decades.",
        "Tardigrades have survived exposure to outer space.",
        "There are far more possible chess games than atoms in the observable universe.",
        "Nagi is Japanese for a calm sea."
    ]

    function start() {
        t = 0;
        fact = Math.floor(Math.random() * facts.length);
        Ui.intro = true;
        keys.forceActiveFocus();
    }
    function stop() { Ui.intro = false; }

    screen: Ui.screen
    visible: Ui.intro && !Ui.locked
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "nagi-intro"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections { target: Ui; function onReplayIntro() { root.start(); } }
    // once per Hyprland session, not on every shell reload
    Process {
        running: true
        command: ["sh", "-c", "f=\"${XDG_RUNTIME_DIR:-/tmp}/nagi-intro-$HYPRLAND_INSTANCE_SIGNATURE\"; [ -e \"$f\" ] || { touch \"$f\"; echo show; }"]
        stdout: StdioCollector { onStreamFinished: if (text.trim() === "show") root.start() }
    }
    FileView {
        path: "/etc/hostname"
        printErrors: false
        onLoaded: root.host = text().trim() || root.host
    }

    FrameAnimation {
        running: root.visible
        onTriggered: {
            const dt = Math.min(0.05, frameTime);
            root.t += dt;
            root.since += dt;
            if (root.since > 1 / 40) { root.since = 0; sky.requestPaint(); }
            if (root.t > root.length) root.stop();
        }
    }
    Timer { interval: 4000; repeat: true; running: root.visible; onTriggered: root.fact = (root.fact + 1) % root.facts.length }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        opacity: Math.min(1, (root.length - root.t) * 2)
        Keys.onPressed: e => { if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Escape || e.key === Qt.Key_Space) root.stop(); }

        Rectangle { anchors.fill: parent; color: Theme.background; opacity: 0.93 }
        Canvas {
            id: sky
            width: parent.width / 2
            height: parent.height / 2
            scale: 2
            transformOrigin: Item.TopLeft
            onPaint: Fx.draw(getContext("2d"), width, height, root.t, [Theme.accent.toString(), Theme.accent2.toString(), Theme.foreground.toString()])
        }
        MouseArea { anchors.fill: parent; onClicked: root.stop() }

        Column {
            anchors.centerIn: parent
            spacing: 12
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "hi, " + root.host
                textFormat: Text.PlainText
                color: Theme.accent
                style: Text.Outline
                styleColor: Theme.background
                font { family: Theme.font; pixelSize: 96; weight: Font.Black }
                scale: Math.min(1, root.t * 1.4)
                Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutBack } }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "welcome back, " + Quickshell.env("USER"); font.pixelSize: 22 }
            Card {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 620; height: 86
                radius: Theme.radius
                color: Theme.panel
                Column {
                    anchors.centerIn: parent
                    spacing: 5
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: "did you know?"; color: Theme.accent2; font.bold: true }
                    Label {
                        width: 580
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: root.facts[root.fact]
                        font.pixelSize: 15
                    }
                }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "press Enter"; color: Theme.muted }
        }
    }
}
