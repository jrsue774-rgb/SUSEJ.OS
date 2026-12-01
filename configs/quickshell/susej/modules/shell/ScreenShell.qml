import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.modules.desktop
import qs.modules.bar
import qs.modules.dock
import qs.modules.sysmon
import qs.services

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
            onStatsClicked: ShellState.toggle("sysmon")
            onWallpaperClicked: ShellState.toggle("wallpaper")
        }
    }

    PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-dock"
        anchors { bottom: true; left: true; right: true }
        implicitHeight: dock.implicitHeight + met.margin
        exclusiveZone: met.dockH + met.margin
        color: "transparent"
        mask: Region { item: dock.popupOpen ? dock : dock.body }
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

    // monitor desplegable en pantallas compactas (capa superior, bajo la barra)
    LazyLoader {
      active: met.compact && ShellState.sysmonOpen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-sysmon"
        WlrLayershell.layer: WlrLayer.Top
        anchors { top: true; right: true }
        margins { top: met.gap; right: met.margin }
        exclusiveZone: 0
        implicitWidth: pop.width
        implicitHeight: pop.implicitHeight
        color: "transparent"
        SysMonPanel {
            id: pop
            m: met
            closable: true
            width: Math.min(implicitWidth, sc.modelData.width - 2 * met.margin)
            maxHeight: sc.modelData.height - 2 * met.barH - met.dockH - 4 * met.margin
            onCloseRequested: ShellState.close()
        }
      }
    }

    // selector de fondos (capa superior, centrado bajo la barra; Esc cierra)
    LazyLoader {
      active: ShellState.wallpaperOpen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-wallpaper"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        anchors { top: true }
        margins.top: met.gap
        exclusiveZone: 0
        implicitWidth: picker.width
        implicitHeight: picker.implicitHeight
        color: "transparent"
        WallpaperPicker {
            id: picker
            m: met
            focus: true
            maxWidth: sc.modelData.width - 2 * met.margin
            maxHeight: sc.modelData.height - met.barH - met.dockH - 4 * met.margin
            onCloseRequested: ShellState.close()
            Keys.onEscapePressed: ShellState.close()
        }
      }
    }
}
