import QtQuick
import QtQuick.Shapes
import qs.theme

// Anillo de progreso (0..1). value < 0 → anillo vacío (no disponible).
Item {
    id: r
    property real value: 0
    property color color: Theme.accent
    property color color2: Theme.accent2
    property real thickness: Math.max(3, width * 0.09)
    property string label: ""

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {   // pista
            strokeColor: Qt.rgba(1, 1, 1, 0.08)
            strokeWidth: r.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: (r.width - r.thickness) / 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {   // valor
            strokeWidth: r.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            strokeColor: r.color
            PathAngleArc {
                centerX: r.width / 2; centerY: r.height / 2
                radiusX: (r.width - r.thickness) / 2; radiusY: radiusX
                startAngle: -90
                sweepAngle: Math.max(0, Math.min(1, r.value)) * 360
                Behavior on sweepAngle { enabled: Theme.anim; NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
    }
    // brillo interior
    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 2 * r.thickness - 4; height: width; radius: width / 2
        color: Qt.rgba(r.color.r, r.color.g, r.color.b, 0.10)
    }
    Text {
        anchors.centerIn: parent
        text: r.label
        color: Theme.textDim
        font.family: Theme.font
        font.pixelSize: Math.max(8, r.width * 0.2)
        font.weight: Font.DemiBold
    }
}
