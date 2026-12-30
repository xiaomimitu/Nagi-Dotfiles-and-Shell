import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import qs.services

// A floating glass panel that animates in, closes on Esc or an outside click.
PanelWindow {
    id: root
    property string name
    property int cardWidth: 400
    property int cardHeight: 300
    property string align: "center"   // horizontal: left, center, right
    property bool middle: false       // vertically centred instead of hugging the bar
    default property alias content: inner.data
    readonly property bool open: Ui.panel === name
    signal opened()

    screen: Ui.screen
    visible: open || card.opacity > 0.01
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "nagi-popup"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onOpenChanged: if (open) { scope.forceActiveFocus(); opened(); }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }

    FocusScope {
        id: scope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.close()

        // kept under the blur rule's ignore_alpha, so only the panel itself is frosted
        RectangularShadow {
            anchors.fill: card
            radius: card.radius
            blur: 48
            spread: 2
            opacity: card.opacity
            scale: card.scale
            color: Theme.alpha(Theme.accent, Config.maximal ? 0.55 : 0.28)
        }

        Rectangle {
            id: card
            width: root.cardWidth
            height: root.cardHeight
            x: root.align === "left" ? 14 : root.align === "right" ? parent.width - width - 14 : (parent.width - width) / 2
            y: root.middle ? (parent.height - height) / 2
                : Theme.barBottom ? parent.height - height - 54 - (root.open ? 0 : -30)
                : 54 + (root.open ? 0 : -30)
            radius: Theme.radius
            color: Theme.panel
            border.color: Theme.border
            border.width: Theme.borderWidth
            opacity: root.open ? 1 : 0
            scale: root.open ? 1 : 0.9
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
            Behavior on y { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }

            transform: Rotation {
                origin.x: card.width / 2; origin.y: Theme.barBottom ? card.height : 0
                axis { x: 1; y: 0; z: 0 }
                angle: root.open || !Config.maximal ? 0 : (Theme.barBottom ? 55 : -55)
                Behavior on angle { NumberAnimation { duration: Theme.duration * 1.4; easing.type: Easing.OutBack } }
            }

            MouseArea { anchors.fill: parent }
            Loader {
                anchors.fill: parent
                active: Config.maximal && root.visible
                sourceComponent: Particles { count: 14; opacity: 0.45; running: root.open; clip: true }
            }
            FlowBorder { radius: card.radius; thickness: 3; running: root.open }
            Item { id: inner; anchors.fill: parent; anchors.margins: 16 }
        }
    }
}
