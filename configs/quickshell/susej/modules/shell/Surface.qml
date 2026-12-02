import QtQuick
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

// Composición completa de UNA pantalla como Item (usada por la vista previa).
// En Hyprland real las mismas piezas van en ventanas layer-shell (ScreenShell).
Item {
    id: s
    Metrics { id: met; w: s.width; h: s.height }
    property alias metrics: met

    DesktopLayer {
        anchors.fill: parent
        m: met
        reserveLeft: met.railVisible ? met.railW + met.margin : 0
        reserveBottom: met.dockH + met.margin
    }
    Bar {
        id: bar
        m: met
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: met.margin }
        onStatsClicked: ShellState.toggle("sysmon")
        onWallpaperClicked: ShellState.toggle("wallpaper")
        onBellClicked: ShellState.toggle("notifs")
        onQuickClicked: ShellState.toggle("quick")
    }
    SideDock {
        visible: met.railVisible
        m: met
        x: met.margin
        // centrado en el hueco entre barra y dock
        y: bar.y + bar.height + Math.max(met.gap, (s.height - bar.y - bar.height - met.dockH - met.margin - height) / 2)
    }
    Dock {
        m: met
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: met.margin }
    }

    // monitor desplegable (solo pantallas compactas)
    Loader {
        active: met.compact && ShellState.sysmonOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: SysMonPanel {
            m: met
            closable: true
            width: Math.min(implicitWidth, s.width - 2 * met.margin)
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // avisos emergentes y centro de notificaciones (arriba a la derecha)
    NotifPopups {
        m: met
        z: 10
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
    }
    Loader {
        active: ShellState.notifsOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: NotifCenter {
            m: met
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // calendario
    Loader {
        active: ShellState.calendarOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: CalendarPanel { m: met; onCloseRequested: ShellState.close() }
    }

    // controles rápidos
    Loader {
        active: ShellState.quickOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: QuickPanel {
            m: met
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // lanzador de apps (encima de todo)
    Loader {
        active: ShellState.launcherOpen
        anchors.fill: parent
        z: 20
        sourceComponent: LauncherOverlay {
            m: met
            onCloseRequested: ShellState.close()
        }
    }

    // selector de fondos
    Loader {
        active: ShellState.wallpaperOpen
        anchors { horizontalCenter: parent.horizontalCenter; top: bar.bottom; topMargin: met.gap }
        sourceComponent: WallpaperPicker {
            m: met
            maxWidth: s.width - 2 * met.margin
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }
}
