import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.modules.desktop
import qs.modules.bar
import qs.modules.dock

// Shell de una pantalla en Hyprland: escritorio + barra + docks (layer-shell).
// Barra, dock y dock lateral reservan su espacio (exclusiveZone): las ventanas
// nunca quedan debajo. Solo la parte visible recibe clics (mask).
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
        DesktopLayer {
            anchors.fill: parent
            m: met
            reserveLeft: met.railVisible ? met.railW + met.margin : 0
            reserveBottom: met.dockH + met.margin
        }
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

    PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-dock"
        anchors { bottom: true; left: true; right: true }
        implicitHeight: dock.implicitHeight + met.margin
        exclusiveZone: met.dockH + met.margin
        color: "transparent"
        mask: Region { item: dock.powerOpen ? dock : dock.body }
        Dock {
            id: dock
            m: met
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: met.margin }
        }
    }

    PanelWindow {
        screen: sc.modelData
        visible: met.railVisible
        WlrLayershell.namespace: "susej-rail"
        anchors { left: true }
        margins.left: met.margin
        implicitWidth: rail.implicitWidth
        implicitHeight: rail.implicitHeight
        exclusiveZone: met.railW + met.margin
        color: "transparent"
        mask: Region { item: rail.powerOpen ? rail : rail.body }
        SideDock { id: rail; m: met }
    }
}
