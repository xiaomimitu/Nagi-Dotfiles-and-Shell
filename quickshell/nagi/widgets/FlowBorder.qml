import QtQuick
import QtQuick.Shapes
import qs.services

// A ring of colour that keeps flowing around its parent.
Shape {
    id: root
    property real radius: 16
    property real thickness: 2
    property int period: 3000
    property bool running: true
    property real angle: 0
    anchors.fill: parent
    visible: Config.maximal
    preferredRendererType: Shape.CurveRenderer
    NumberAnimation on angle { from: 0; to: 360; duration: root.period; loops: Animation.Infinite
                               running: root.running && root.visible }

    function box(x, y, w, h, r) {
        r = Math.max(0, Math.min(r, w / 2, h / 2));
        return `M ${x + r} ${y} h ${w - 2 * r} a ${r} ${r} 0 0 1 ${r} ${r} v ${h - 2 * r} a ${r} ${r} 0 0 1 ${-r} ${r} `
             + `h ${2 * r - w} a ${r} ${r} 0 0 1 ${-r} ${-r} v ${2 * r - h} a ${r} ${r} 0 0 1 ${r} ${-r} z `;
    }

    ShapePath {
        strokeWidth: -1
        fillRule: ShapePath.OddEvenFill
        fillGradient: ConicalGradient {
            centerX: root.width / 2; centerY: root.height / 2; angle: root.angle
            GradientStop { position: 0.00; color: Theme.accent }
            GradientStop { position: 0.25; color: Theme.alpha(Theme.accent, 0.15) }
            GradientStop { position: 0.50; color: Theme.accent2 }
            GradientStop { position: 0.75; color: Theme.alpha(Theme.accent2, 0.15) }
            GradientStop { position: 1.00; color: Theme.accent }
        }
        PathSvg {
            path: root.box(0, 0, root.width, root.height, root.radius)
                + root.box(root.thickness, root.thickness, root.width - 2 * root.thickness,
                           root.height - 2 * root.thickness, root.radius - root.thickness)
        }
    }
}
