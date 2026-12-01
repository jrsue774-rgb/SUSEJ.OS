import QtQuick
import qs.theme
import qs.modules.desktop
import qs.modules.bar

// Composición completa de UNA pantalla como Item (usada por la vista previa).
// En Hyprland real las mismas piezas van en ventanas layer-shell (ScreenShell).
Item {
    id: s
    Metrics { id: met; w: s.width; h: s.height }
    property alias metrics: met

    DesktopLayer { anchors.fill: parent; m: met }
    Bar {
        m: met
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: met.margin }
    }
}
