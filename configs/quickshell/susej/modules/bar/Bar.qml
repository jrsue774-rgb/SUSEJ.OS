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

    implicitHeight: m.barH

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: bat && bat.isPresent && bat.isLaptopBattery

    function pct(v) { return Math.round(v * 100) + "%"; }

    // ---------------------------------------------------------- izquierda
    Glass {
        id: left
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: leftRow.implicitWidth + 2 * (m.compact ? 8 : m.px(14))
        radius: m.barRadius

        RowLayout {
            id: leftRow
            anchors.centerIn: parent
            spacing: m.compact ? 6 : m.px(12)

            Image {
                source: Qt.resolvedUrl("../../assets/susej-logo.svg")
                Layout.preferredWidth: m.compact ? m.barH - 8 : m.px(28)
                Layout.preferredHeight: Layout.preferredWidth
                sourceSize: Qt.size(64, 64)
            }
            Txt {
                text: Config.brand
                font.pixelSize: m.compact ? m.barFs + 1 : m.px(19)
                font.weight: Font.Bold
                font.letterSpacing: 1
                visible: bar.width >= 760
            }
            Rectangle { visible: m.wide; width: 1; Layout.preferredHeight: m.barH * 0.45; color: Theme.stroke }
            Txt { visible: m.wide; text: Config.tagline; font.pixelSize: m.barFs; color: Theme.textDim }
            Item { visible: !m.compact; Layout.preferredWidth: m.px(6) }
            Workspaces { m: bar.m }
        }
    }

    // ---------------------------------------------------------- derecha
    Glass {
        id: right
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: rightRow.implicitWidth + 2 * (m.compact ? 9 : m.px(16))
        radius: m.barRadius

        RowLayout {
            id: rightRow
            anchors.centerIn: parent
            spacing: m.compact ? 8 : m.px(20)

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

            // red (datos reales de NetworkManager)
            Ico {
                font.pixelSize: m.barIcon
                name: Net.kind === "wifi" ? "wifi" : Net.kind === "ethernet" ? "eth" : "netOff"
                color: Net.kind === "none" ? Theme.textMute : Theme.text
            }
            // batería (solo si existe)
            StatChip {
                visible: bar.hasBat
                m: bar.m
                icon: bar.hasBat && bat.state === UPowerDeviceState.Charging ? "batChg" : "bat"
                label: ""
                value: bar.hasBat ? bar.pct(bat.percentage) : ""
                valueColor: bar.hasBat && bat.percentage < 0.2 ? Theme.danger : Theme.text
            }
            Rectangle { visible: !m.compact; width: 1; Layout.preferredHeight: m.barH * 0.45; color: Theme.stroke }
            BarClock { m: bar.m }
            // fondos de pantalla
            Item {
                Layout.preferredWidth: m.barIcon + 8; Layout.preferredHeight: m.barIcon + 8
                Ico { anchors.centerIn: parent; name: "image"; font.pixelSize: m.barIcon; color: wpMa.containsMouse || ShellState.wallpaperOpen ? Theme.text : Theme.textDim }
                Clickable { id: wpMa; anchors.fill: parent; onClicked: bar.wallpaperClicked() }
            }
            // notificaciones
            Item {
                Layout.preferredWidth: m.barIcon + 8; Layout.preferredHeight: m.barIcon + 8
                Ico { anchors.centerIn: parent; name: "bell"; font.pixelSize: m.barIcon; color: bellMa.containsMouse ? Theme.text : Theme.textDim }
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
