import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.theme
import qs.services
import qs.widgets

// Panel «Monitor del sistema»: valores reales de /proc y /sys. Lo que el
// hardware/driver no expone se muestra como «N/D» / «No disponible».
// Si no cabe en `maxHeight`, se desplaza con scroll.
Glass {
    id: panel
    required property var m
    property real maxHeight: 10000
    property bool closable: false
    property bool showProcs: false
    signal closeRequested()
    property bool hideable: false        // monitor fijo del escritorio: X para ocultarlo (se recuerda)
    signal hideRequested()

    radius: m.radius
    implicitWidth: m.wide ? m.px(350) : m.px(300)
    implicitHeight: Math.min(maxHeight, content.implicitHeight + 2 * pad)
    readonly property int pad: m.px(16)

    // consultar GPU/procesos solo mientras el panel se ve
    property bool _counted: false
    function _sync() {
        if (visible && !_counted) { Stats.detailUsers++; _counted = true; }
        else if (!visible && _counted) { Stats.detailUsers--; _counted = false; }
    }
    Component.onCompleted: _sync()
    onVisibleChanged: _sync()
    Component.onDestruction: if (_counted) Stats.detailUsers--

    function gb(v) { return v >= 100 ? v.toFixed(0) : v.toFixed(1); }

    Flickable {
        id: flick
        anchors { fill: parent; margins: panel.pad }
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: flick.contentHeight > flick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }

        ColumnLayout {
            id: content
            width: flick.width
            spacing: m.px(12)

            // cabecera
            RowLayout {
                Layout.fillWidth: true
                spacing: m.px(10)
                Ico { name: "pulse"; font.pixelSize: m.iconSz; color: Theme.accent }
                Txt { text: "Monitor del sistema"; font.pixelSize: m.fsLg; font.weight: Font.DemiBold; Layout.fillWidth: true }
                Ico {   // ocultar el monitor fijo
                    visible: panel.hideable && !panel.closable
                    name: "close"
                    font.pixelSize: m.iconSz - 2; color: hideMa.containsMouse ? Theme.text : Theme.textDim
                    Clickable { id: hideMa; anchors.fill: parent; anchors.margins: -8; onClicked: panel.hideRequested() }
                }
                Ico {
                    name: panel.closable ? "close" : (panel.showProcs ? "chevDown" : "chevRight")
                    font.pixelSize: m.iconSz - 2; color: hdr.containsMouse ? Theme.text : Theme.textDim
                    Clickable {
                        id: hdr; anchors.fill: parent; anchors.margins: -8
                        onClicked: panel.closable ? panel.closeRequested() : (panel.showProcs = !panel.showProcs)
                    }
                }
            }

            MetricRow {
                Layout.fillWidth: true; m: panel.m
                label: "CPU"; value: Stats.cpu; hist: Stats.cpuHist; color: Theme.accent
                sub: (Stats.cpuGhz > 0 ? Stats.cpuGhz.toFixed(1) + " GHz" : "") + (Stats.cores > 0 ? (Stats.cpuGhz > 0 ? " · " : "") + Stats.cores + " núcleos" : "")
            }
            MetricRow {
                Layout.fillWidth: true; m: panel.m
                label: "RAM"; value: Stats.mem; hist: Stats.memHist; color: Theme.accent2
                sub: panel.gb(Stats.memUsed) + " / " + panel.gb(Stats.memTotal) + " GB"
            }
            MetricRow {
                Layout.fillWidth: true; m: panel.m
                label: "GPU"; value: Stats.gpu; hist: Stats.gpuHist; color: Theme.danger
                sub: Stats.gpuMhz > 0 ? (Stats.gpuMhz >= 1000 ? (Stats.gpuMhz / 1000).toFixed(1) + " GHz" : Stats.gpuMhz + " MHz")
                                      : (Stats.gpuDriver !== "" ? Stats.gpuDriver : "sin GPU")
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.stroke }

            InfoRow {
                Layout.fillWidth: true; m: panel.m; icon: "temp"; label: "Temperatura CPU"
                value: Stats.temp < 0 ? "No disponible" : Math.round(Stats.temp) + " °C"
                sub: Stats.gpuTemp > 0 ? "GPU " + Math.round(Stats.gpuTemp) + " °C" : ""
                valueColor: Stats.temp < 0 ? Theme.textMute : (Stats.temp >= 85 ? Theme.danger : Theme.text)
            }
            InfoRow {
                Layout.fillWidth: true; m: panel.m; icon: "disk"; label: "Disco ( / )"
                value: Stats.diskTotal > 0 ? Math.round(Stats.diskUsed / Stats.diskTotal * 100) + "%  ·  libre " + panel.gb(Stats.diskTotal - Stats.diskUsed) + " GB" : "N/D"
                sub: Stats.diskTotal > 0 ? panel.gb(Stats.diskUsed) + " / " + panel.gb(Stats.diskTotal) + " GB" : ""
                bar: Stats.diskTotal > 0 ? Stats.diskUsed / Stats.diskTotal : -1
            }
            InfoRow {
                Layout.fillWidth: true; m: panel.m
                icon: Net.kind === "wifi" ? "wifi" : Net.kind === "ethernet" ? "eth" : "netOff"
                label: Net.kind === "none" ? "Sin conexión" : (Net.name !== "" ? Net.name : "Red")
                value: "↓ " + Stats.rateText(Stats.netRx) + "   ↑ " + Stats.rateText(Stats.netTx)
                sub: Net.kind === "wifi" && Net.signal >= 0 ? Net.signal + "%" : ""
            }
            BarGraph {
                Layout.fillWidth: true
                Layout.preferredHeight: m.px(38)
                values: Stats.netHist
            }

            // procesos (desplegable con la flecha; siempre visibles en el panel compacto)
            ColumnLayout {
                visible: panel.showProcs || panel.closable
                Layout.fillWidth: true
                spacing: m.px(4)
                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.stroke }
                RowLayout {
                    Layout.fillWidth: true
                    Txt { text: "Procesos"; font.pixelSize: m.fsSm; color: Theme.textDim; Layout.fillWidth: true }
                    Txt { text: "CPU"; font.pixelSize: m.fsSm; color: Theme.textDim; Layout.preferredWidth: m.px(48); horizontalAlignment: Text.AlignRight }
                    Txt { text: "RAM"; font.pixelSize: m.fsSm; color: Theme.textDim; Layout.preferredWidth: m.px(48); horizontalAlignment: Text.AlignRight }
                }
                Repeater {
                    model: Stats.procs
                    delegate: RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        Txt { text: modelData.name; font.pixelSize: m.fsSm + 1; Layout.fillWidth: true }
                        Txt { text: modelData.cpu.toFixed(1) + "%"; font.pixelSize: m.fsSm + 1; Layout.preferredWidth: m.px(48); horizontalAlignment: Text.AlignRight }
                        Txt { text: modelData.mem.toFixed(1) + "%"; font.pixelSize: m.fsSm + 1; color: Theme.textDim; Layout.preferredWidth: m.px(48); horizontalAlignment: Text.AlignRight }
                    }
                }
            }
        }
    }
}
