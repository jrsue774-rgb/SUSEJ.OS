import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.widgets

// Barra superior SUSEJ: tres grupos de cristal (marca+escritorios | reproductor | sistema+hora).
// El grupo central se adapta al hueco que dejan los laterales y nunca se superpone.
Item {
    id: bar
    required property var m
    signal bellClicked()
    signal statsClicked()
    signal wallpaperClicked()
    signal quickClicked()

    implicitHeight: m.barH

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: bat && bat.isPresent && bat.isLaptopBattery

    function pct(v) { return Math.round(v * 100) + "%"; }

    // ---------------------------------------------------------- izquierda
    Glass {
        id: left
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: leftRow.implicitWidth + 2 * m.barPadX
        radius: m.barRadius

        RowLayout {
            id: leftRow
            anchors.centerIn: parent
            spacing: m.c(6, 9, 12)

            Image {
                source: Qt.resolvedUrl("../../assets/susej-logo.svg")
                Layout.preferredWidth: m.logoSz
                Layout.preferredHeight: Layout.preferredWidth
                sourceSize: Qt.size(64, 64)
            }
            Txt {
                text: Config.brand
                font.pixelSize: m.c(13, 15, 17)
                font.weight: Font.Bold
                font.letterSpacing: 1
                visible: bar.width >= 760
            }
            Rectangle { visible: m.wide; width: 1; Layout.preferredHeight: m.barH * 0.45; color: Theme.stroke }
            Txt { visible: m.wide; text: Config.tagline; font.pixelSize: m.barFs; color: Theme.textDim }
            Item { visible: !m.compact; Layout.preferredWidth: m.c(0, 2, 6) }
            Workspaces { m: bar.m }
        }
    }

    // ---------------------------------------------------------- derecha
    Glass {
        id: right
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: rightRow.implicitWidth + 2 * m.barPadX
        radius: m.barRadius

        RowLayout {
            id: rightRow
            anchors.centerIn: parent
            spacing: m.barSpace

            // medianas/grandes: mostrar / ocultar el monitor del sistema fijo (igual que Super+Shift+M)
            Rectangle {
                visible: !m.compact
                Layout.preferredHeight: m.barH - 10; Layout.preferredWidth: Layout.preferredHeight
                radius: height / 2
                color: monMa.containsMouse || Settings.sysmonShown ? Theme.glassHi : "transparent"
                border.width: Settings.sysmonShown ? 1 : 0
                border.color: Theme.strokeHi
                Ico { anchors.centerIn: parent; name: "pulse"; font.pixelSize: m.barIcon; color: Settings.sysmonShown ? Theme.accent : Theme.textDim }
                Clickable { id: monMa; anchors.fill: parent; onClicked: Settings.toggleSysmon() }
            }
            // medianas/grandes: CPU, RAM y temperatura por separado
            StatChip { visible: !m.compact; m: bar.m; icon: "cpu"; label: "CPU"; value: bar.pct(Stats.cpu) }
            StatChip { visible: !m.compact; m: bar.m; icon: "ram"; label: "RAM"; value: bar.pct(Stats.mem) }
            StatChip {
                visible: !m.compact; m: bar.m; icon: "temp"; label: "Temp"
                value: Stats.temp < 0 ? "N/D" : Math.round(Stats.temp) + "°C"
                valueColor: Stats.temp >= 85 ? Theme.danger : Theme.text
            }
            // compacta: un solo botón que agrupa el sistema (abre el monitor)
            Rectangle {
                visible: m.compact
                Layout.preferredHeight: m.barH - 6; Layout.preferredWidth: compactStats.implicitWidth + 14
                radius: 8
                color: statsMa.containsMouse ? Theme.glassHi : "transparent"
                Row {
                    id: compactStats
                    anchors.centerIn: parent
                    spacing: 5
                    Ico { name: "chart"; font.pixelSize: m.barIcon; color: Theme.textDim }
                    Txt { text: bar.pct(Stats.cpu); font.pixelSize: m.barFsSm + 1 }
                }
                Clickable { id: statsMa; anchors.fill: parent; onClicked: bar.statsClicked() }
            }

            // grabación en curso: tiempo y clic para detener
            Rectangle {
                visible: Capture.recording
                Layout.preferredHeight: m.barH - (m.compact ? 6 : 10)
                Layout.preferredWidth: recRow.implicitWidth + 16
                radius: height / 2
                color: recMa.containsMouse ? Theme.danger : Theme.dangerSoft
                Behavior on color { ColorAnimation { duration: 150 } }
                Row {
                    id: recRow
                    anchors.centerIn: parent
                    spacing: 5
                    Ico { anchors.verticalCenter: parent.verticalCenter; name: recMa.containsMouse ? "stop" : "record"; font.pixelSize: m.barIcon - 2; color: recMa.containsMouse ? "white" : Theme.danger }
                    Txt { text: Math.floor(Capture.seconds / 60) + ":" + ("0" + Capture.seconds % 60).slice(-2); font.pixelSize: m.barFsSm; font.weight: Font.DemiBold }
                }
                Clickable { id: recMa; anchors.fill: parent; onClicked: Capture.stop() }
            }
            // controles rápidos: un botón con ajustes + red + batería (abre el panel)
            Rectangle {
                Layout.preferredHeight: m.barH - (m.compact ? 6 : 10)
                Layout.preferredWidth: quickRow.implicitWidth + (m.compact ? 12 : 16)
                radius: height / 2
                color: quickMa.containsMouse || ShellState.quickOpen ? Theme.glassHi : "transparent"
                border.width: ShellState.quickOpen ? 1 : 0
                border.color: Theme.strokeHi
                Row {
                    id: quickRow
                    anchors.centerIn: parent
                    spacing: m.compact ? 6 : m.c(0, 8, 10)
                    Ico { anchors.verticalCenter: parent.verticalCenter; name: "tune"; font.pixelSize: m.barIcon; color: Theme.textDim }
                    // red (datos reales de NetworkManager)
                    Ico {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: m.barIcon
                        name: Net.kind === "wifi" ? "wifi" : Net.kind === "ethernet" ? "eth" : "netOff"
                        color: Net.kind === "none" ? Theme.textMute : Theme.text
                    }
                    // batería (solo si existe)
                    StatChip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: bar.hasBat
                        m: bar.m
                        icon: bar.hasBat && bat.state === UPowerDeviceState.Charging ? "batChg" : "bat"
                        label: ""
                        value: bar.hasBat ? bar.pct(bat.percentage) : ""
                        valueColor: bar.hasBat && bat.percentage < 0.2 ? Theme.danger : Theme.text
                    }
                }
                Clickable { id: quickMa; anchors.fill: parent; onClicked: bar.quickClicked() }
            }
            Rectangle { visible: !m.compact; width: 1; Layout.preferredHeight: m.barH * 0.45; color: Theme.stroke }
            // hora (clic → calendario)
            Item {
                Layout.preferredWidth: barClock.implicitWidth
                Layout.preferredHeight: barClock.implicitHeight
                BarClock { id: barClock; m: bar.m; anchors.fill: parent }
                Clickable { anchors.fill: parent; anchors.margins: -4; onClicked: ShellState.toggle("calendar") }
            }
            // fondos de pantalla
            Item {
                Layout.preferredWidth: m.barIcon + 8; Layout.preferredHeight: m.barIcon + 8
                Ico { anchors.centerIn: parent; name: "image"; font.pixelSize: m.barIcon; color: wpMa.containsMouse || ShellState.wallpaperOpen ? Theme.text : Theme.textDim }
                Clickable { id: wpMa; anchors.fill: parent; onClicked: bar.wallpaperClicked() }
            }
            // notificaciones
            Item {
                Layout.preferredWidth: m.barIcon + 8; Layout.preferredHeight: m.barIcon + 8
                Ico {
                    anchors.centerIn: parent
                    name: Notifs.dnd ? "bellOff" : "bell"
                    font.pixelSize: m.barIcon
                    color: bellMa.containsMouse || ShellState.notifsOpen ? Theme.text : (Notifs.dnd ? Theme.accent2 : Theme.textDim)
                }
                // contador de no leídas
                Rectangle {
                    visible: Notifs.unread > 0
                    anchors { right: parent.right; top: parent.top; rightMargin: -2; topMargin: -1 }
                    width: Math.max(height, badge.implicitWidth + 6); height: m.barFsSm + 4
                    radius: height / 2
                    color: Theme.danger
                    Txt { id: badge; anchors.centerIn: parent; text: Notifs.unread > 9 ? "9+" : Notifs.unread; font.pixelSize: m.barFsSm - 1; font.weight: Font.Bold; color: "white" }
                }
                Clickable { id: bellMa; anchors.fill: parent; onClicked: bar.bellClicked() }
            }
        }
    }

    // ---------------------------------------------------------- centro (reproductor)
    readonly property real centerRoom: width - left.width - right.width - 2 * m.gap
    Glass {
        id: center
        radius: m.barRadius
        anchors { top: parent.top; bottom: parent.bottom }
        // centrado en la pantalla si cabe; si no, en el hueco libre
        x: {
            var ideal = (bar.width - width) / 2;
            var minX = left.width + m.gap, maxX = bar.width - right.width - m.gap - width;
            return Math.max(minX, Math.min(ideal, maxX));
        }
        width: player.implicitWidth
        visible: bar.centerRoom >= width
        MiniPlayer {
            id: player
            m: bar.m
            anchors.fill: parent
            level: bar.centerRoom >= 420 ? 2 : (bar.centerRoom >= 200 ? 1 : 0)
        }
    }
}
