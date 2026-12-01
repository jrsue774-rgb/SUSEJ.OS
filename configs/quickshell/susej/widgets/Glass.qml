import QtQuick
import qs.theme

// Panel de cristal SUSEJ: fondo translúcido, borde luminoso sutil.
Rectangle {
    id: g
    property bool hovered: false
    property bool glow: false          // borde de acento (elemento activo)
    color: hovered ? Theme.glassHi : Theme.glass
    border.width: 1
    border.color: glow ? Theme.strokeHi : Theme.stroke
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    // brillo superior (reflejo de cristal)
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 1 }
        height: Math.min(parent.height / 2, 24)
        radius: g.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.06) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
}
