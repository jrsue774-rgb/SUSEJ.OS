import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme
import qs.modules.desktop
import qs.modules.bar
import qs.modules.dock
import qs.modules.sysmon
import qs.modules.notif
import qs.modules.launcher
import qs.modules.quick
import qs.modules.calendar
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
            reserveBottom: met.railVisible ? 0 : met.dockH + met.margin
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
            onBellClicked: ShellState.toggle("notifs")
            onQuickClicked: ShellState.toggle("quick")
        }
    }

    PanelWindow {
        screen: sc.modelData
        visible: !met.railVisible            // un solo dock: el inferior solo si no cabe el lateral
        WlrLayershell.namespace: "susej-dock"
        // teclado solo con el menú de energía o de app abierto (Esc, flechas); al cerrarlo se suelta
        WlrLayershell.keyboardFocus: dock.popupOpen && sc.focusedScreen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        anchors { bottom: true; left: true; right: true }
        implicitHeight: dock.implicitHeight + met.margin
        exclusiveZone: met.dockH + met.margin
        color: "transparent"
        mask: Region { item: dock.popupOpen ? dock : dock.body }
        Dock {
            id: dock
            m: met
            focus: true
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: met.margin }
        }
    }

    PanelWindow {
        screen: sc.modelData
        visible: met.railVisible
        WlrLayershell.namespace: "susej-rail"
        WlrLayershell.keyboardFocus: rail.popupOpen && sc.focusedScreen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        anchors { left: true }
        margins.left: met.margin
        implicitWidth: rail.implicitWidth
        implicitHeight: rail.implicitHeight
        exclusiveZone: met.railW + met.margin
        color: "transparent"
        mask: Region { item: rail.popupOpen ? rail : rail.body }
        SideDock { id: rail; m: met; focus: true; maxH: sc.modelData.height - met.barH - 3 * met.margin }
    }

    // monitor desplegable, sobre las ventanas (Super+M; en compacto también desde la barra)
    LazyLoader {
      active: ShellState.sysmonOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-sysmon"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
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
            focus: true
            Keys.onEscapePressed: ShellState.close()
            width: Math.min(implicitWidth, sc.modelData.width - 2 * met.margin)
            maxHeight: sc.modelData.height - 2 * met.barH - met.dockH - 4 * met.margin
            onCloseRequested: ShellState.close()
        }
      }
    }

    // pantalla con el foco (Hyprland); sin Hyprland, la principal
    readonly property bool focusedScreen: Apps.hypr && Hyprland.focusedMonitor
        ? Hyprland.focusedMonitor.name === sc.modelData.name : sc.primary

    // lanzador de apps: cubre la pantalla (clic fuera = cerrar), teclado exclusivo
    LazyLoader {
      active: ShellState.launcherOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        LauncherOverlay {
            anchors.fill: parent
            m: met
            onCloseRequested: ShellState.close()
        }
      }
    }

    // avisos emergentes: solo en la pantalla principal, capa Overlay (sobre todo)
    readonly property bool primary: Quickshell.screens.length === 0 || sc.modelData === Quickshell.screens[0]
    LazyLoader {
      active: sc.primary && Notifs.popups.length > 0
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-notif"
        WlrLayershell.layer: WlrLayer.Overlay
        anchors { top: true; right: true }
        margins { top: met.gap; right: met.margin }
        exclusiveZone: 0
        implicitWidth: pops.width
        implicitHeight: Math.max(1, pops.implicitHeight)
        color: "transparent"
        NotifPopups { id: pops; m: met }
      }
    }

    // controles rápidos (barra), arriba a la derecha; solo en la pantalla con el foco
    LazyLoader {
      active: ShellState.quickOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-quick"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        anchors { top: true; right: true }
        margins { top: met.gap; right: met.margin }
        exclusiveZone: 0
        implicitWidth: quick.width
        implicitHeight: quick.implicitHeight
        color: "transparent"
        QuickPanel {
            id: quick
            m: met
            focus: true
            maxHeight: sc.modelData.height - met.barH - met.dockH - 4 * met.margin
            onCloseRequested: ShellState.close()
            Keys.onEscapePressed: ShellState.close()
        }
      }
    }

    // calendario (clic en el reloj): arriba a la derecha, bajo la hora de la barra
    LazyLoader {
      active: ShellState.calendarOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-calendar"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        anchors { top: true; right: true }
        margins { top: met.gap; right: met.margin }
        exclusiveZone: 0
        implicitWidth: calendar.width
        implicitHeight: calendar.implicitHeight
        color: "transparent"
        CalendarPanel { id: calendar; m: met; onCloseRequested: ShellState.close() }
      }
    }

    // centro de notificaciones (campana de la barra)
    LazyLoader {
      active: ShellState.notifsOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-notifcenter"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        anchors { top: true; right: true }
        margins { top: met.gap; right: met.margin }
        exclusiveZone: 0
        implicitWidth: center.width
        implicitHeight: center.implicitHeight
        color: "transparent"
        NotifCenter {
            id: center
            m: met
            focus: true
            maxHeight: sc.modelData.height - met.barH - met.dockH - 4 * met.margin
            onCloseRequested: ShellState.close()
            Keys.onEscapePressed: ShellState.close()
        }
      }
    }

    // paneles a pantalla completa (carrusel de fondos…): teclado exclusivo, pantalla con el foco
    LazyLoader {
      active: ShellState.overlayOpen && sc.focusedScreen
      PanelWindow {
        screen: sc.modelData
        WlrLayershell.namespace: "susej-overlay"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        Overlays { anchors.fill: parent; m: met }
      }
    }
}
