import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.modules.desktop
import qs.modules.bar

// Shell de una pantalla en Hyprland: capa de escritorio + barra (layer-shell).
Scope {
    id: sc
    required property ShellScreen modelData

    // tamaño LÓGICO de la pantalla (Hyprland ya aplica la escala)
    Metrics { id: met; w: sc.modelData.width; h: sc.modelData.height }

    PanelWindow {
        screen: sc.modelData
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "susej-desktop"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        DesktopLayer { anchors.fill: parent; m: met }
    }

    PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-bar"
        anchors { top: true; left: true; right: true }
        implicitHeight: met.barH + met.margin
        exclusiveZone: met.barH + met.margin
        color: "transparent"
        Bar {
            m: met
            anchors { fill: parent; topMargin: met.margin; leftMargin: met.margin; rightMargin: met.margin }
        }
    }
}
