import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.widgets

// Controles rápidos SUSEJ (desde la barra): volumen, brillo, Wi-Fi, Bluetooth y batería.
// Datos reales (services/Quick + UPower); sin fuente → «No disponible». Con scroll.
Glass {
    id: qp
    required property var m
    property int maxHeight: 600
    signal closeRequested()

    readonly property int pad: m.c(10, 12, 14)
    width: m.compact ? Math.min(330, m.w - 2 * m.margin) : m.c(0, 360, 390)
    implicitHeight: Math.min(maxHeight, header.implicitHeight + content.implicitHeight + 3 * pad)
    radius: m.radius
    glow: true
    color: Theme.panel

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: bat && bat.isPresent && bat.isLaptopBattery

    function pct(v) { return Math.round(v * 100) + " %"; }
    function hm(sec) {
        if (!sec || sec <= 0) return "";
        var h = Math.floor(sec / 3600), mi = Math.round((sec % 3600) / 60);
        return h > 0 ? h + " h " + mi + " min" : mi + " min";
    }
    function batState() {
        if (!hasBat) return "";
        var s = bat.state;
        if (s === UPowerDeviceState.Charging) return "Cargando" + (hm(bat.timeToFull) ? " · llena en " + hm(bat.timeToFull) : "");
        if (s === UPowerDeviceState.Discharging) return "Con batería" + (hm(bat.timeToEmpty) ? " · quedan " + hm(bat.timeToEmpty) : "");
        if (s === UPowerDeviceState.FullyCharged) return "Cargada";
        if (s === UPowerDeviceState.PendingCharge) return "Conectada, sin cargar";
        if (s === UPowerDeviceState.Empty) return "Vacía";
        return "Estado desconocido";
    }
    function wifiIcon(sig) { return sig >= 75 ? "wifi4" : sig >= 50 ? "wifi3" : sig >= 25 ? "wifi2" : "wifi1"; }

    // ------------------------------------------------ cabecera
    RowLayout {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: qp.pad }
        spacing: 8
        Ico { name: "tune"; font.pixelSize: m.barIcon + 2; color: Theme.accent }
        Txt { text: "Controles rápidos"; font.pixelSize: m.barFs + 3; font.weight: Font.DemiBold; Layout.fillWidth: true }
        Txt { visible: Quick.dryRun; text: "vista previa"; font.pixelSize: m.barFsSm; color: Theme.textMute }
        Rectangle {
            Layout.preferredWidth: 24; Layout.preferredHeight: 24; radius: 12
            color: closeMa.containsMouse ? Theme.glassHi : "transparent"
            Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: m.barIcon; color: Theme.textDim }
            Clickable { id: closeMa; anchors.fill: parent; onClicked: qp.closeRequested() }
        }
    }

    // vista previa: SUSEJ_DEMO_QUICK=apariencia baja hasta la sección Apariencia (capturas de prueba)
    Timer {
        running: Config.isPreview && Quickshell.env("SUSEJ_DEMO_QUICK") === "apariencia"
        interval: 900
        onTriggered: flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, aparSection.y))
    }
    Flickable {
        id: flick
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom
                  leftMargin: qp.pad; rightMargin: qp.pad; topMargin: qp.pad; bottomMargin: qp.pad }
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: content
            width: flick.width
            spacing: m.gap

            ToolsGrid { m: qp.m; Layout.fillWidth: true }

            // ---------------------------------------- volumen
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: !Quick.volAvailable || Quick.muted || Quick.volume === 0 ? "volOff" : Quick.volume < 0.34 ? "volLow" : Quick.volume < 0.67 ? "volMid" : "volHigh"
                title: "Volumen"
                available: Quick.volAvailable
                reason: !Quick.ready ? "Leyendo…"
                      : !Quick.pwRunning ? "PipeWire no está en marcha (servicio de usuario pipewire)."
                      : !Quick.wpRunning ? "WirePlumber no está en marcha: PipeWire no puede crear salidas de audio."
                      : Quick.sinks === 0 ? "PipeWire funciona, pero no hay ninguna salida de audio: ¿la VM tiene dispositivo de sonido?"
                      : "No hay salida de audio predeterminada (wpctl)."
                status: Quick.muted ? "Silenciado · " + qp.pct(Quick.volume) : qp.pct(Quick.volume)
                trailing: Rectangle {
                    width: muteTxt.implicitWidth + 18; height: 24; radius: 12
                    color: Quick.muted ? Theme.dangerSoft : (muteMa.containsMouse ? Theme.glassHi : "transparent")
                    border.width: 1; border.color: Quick.muted ? Theme.danger : Theme.stroke
                    Txt { id: muteTxt; anchors.centerIn: parent; text: Quick.muted ? "Activar sonido" : "Silenciar"; font.pixelSize: m.barFsSm }
                    Clickable { id: muteMa; anchors.fill: parent; onClicked: Quick.toggleMute() }
                }
                Slider {
                    Layout.fillWidth: true
                    value: Quick.volume
                    fill: Quick.muted ? Theme.textMute : Theme.accent
                    onMoved: function (v) { Quick.setVolume(v); }
                }
            }

            // ---------------------------------------- brillo
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: "bright"
                iconColor: "#ffc04d"
                title: "Brillo"
                available: Quick.briAvailable
                reason: Quick.ready ? "Esta pantalla no tiene brillo controlable (brightnessctl no encuentra «backlight»; normal en una VM)." : "Leyendo…"
                status: Quick.brightness + " %"
                Slider {
                    Layout.fillWidth: true
                    value: Quick.brightness / 100
                    fill: "#ffc04d"
                    onMoved: function (v) { Quick.setBrightness(v * 100); }
                }
            }

            // ---------------------------------------- modo noche
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: "moon"; iconColor: "#ffb36b"
                title: "Modo noche"
                available: Night.available
                reason: "Falta hyprsunset o la sesión no es de Hyprland."
                status: Night.error !== "" ? Night.error : Night.on ? "Encendido · " + Night.temp + " K" : "Apagado"
                trailing: Toggle { checked: Night.on; onColor: "#e08a3c"; onToggled: Night.toggle() }
                Slider {   // a la derecha, más cálido
                    Layout.fillWidth: true
                    visible: Night.on
                    value: (6000 - Night.temp) / 3500
                    fill: "#ffb36b"
                    onMoved: function (v) { Night.setTemp(6000 - v * 3500); }
                }
            }

            // ---------------------------------------- Wi-Fi
            QuickSection {
                id: wifiSec
                m: qp.m
                Layout.fillWidth: true
                property string pwFor: ""        // red cuya contraseña se está escribiendo
                icon: Quick.wifiEnabled ? "wifi" : "wifiOff"
                title: "Wi-Fi"
                available: Quick.wifiAvailable
                reason: !Quick.ready ? "Leyendo…"
                      : !Quick.nmAvailable ? "NetworkManager (nmcli) no está disponible."
                      : "No hay adaptador Wi-Fi."
                status: {
                    if (!Quick.wifiEnabled) return "Desactivado";
                    var a = Quick.networks.filter(function (n) { return n.active; });
                    return a.length ? "Conectado a " + a[0].ssid : "Activado · sin conexión";
                }
                trailing: Row {
                    spacing: 8
                    Rectangle {
                        visible: Quick.wifiEnabled
                        width: 24; height: 24; radius: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: rsMa.containsMouse ? Theme.glassHi : "transparent"
                        Ico { anchors.centerIn: parent; name: "refresh"; font.pixelSize: m.barIcon; color: Theme.textDim }
                        Clickable { id: rsMa; anchors.fill: parent; onClicked: Quick.rescan() }
                    }
                    Toggle { anchors.verticalCenter: parent.verticalCenter; checked: Quick.wifiEnabled; onToggled: Quick.setWifi(!Quick.wifiEnabled) }
                }

                Txt {
                    visible: Quick.wifiEnabled && Quick.networks.length === 0
                    text: "No se ven redes. Pulsa ↻ para buscar."
                    font.pixelSize: m.barFsSm; color: Theme.textMute
                }
                Repeater {
                    model: Quick.networks.slice(0, 8)
                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 4
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: m.c(30, 32, 34)
                            radius: 8
                            color: netMa.containsMouse ? Theme.glassHi : (modelData.active ? Theme.accentFaint : "transparent")
                            RowLayout {
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                spacing: 8
                                Ico { name: qp.wifiIcon(modelData.signal); font.pixelSize: m.barIcon; color: modelData.active ? Theme.accent : Theme.textDim }
                                Txt { Layout.fillWidth: true; text: modelData.ssid; font.pixelSize: m.barFs; font.weight: modelData.active ? Font.DemiBold : Font.Medium }
                                Ico { visible: modelData.secure; name: "lock"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                                Txt { text: modelData.active ? "Conectada" : modelData.signal + " %"; font.pixelSize: m.barFsSm; color: modelData.active ? Theme.accent : Theme.textMute }
                            }
                            Clickable {
                                id: netMa; anchors.fill: parent
                                onClicked: {
                                    if (modelData.active) Quick.disconnect(modelData.ssid);
                                    else if (modelData.secure) wifiSec.pwFor = (wifiSec.pwFor === modelData.ssid ? "" : modelData.ssid);
                                    else Quick.connect(modelData.ssid, "");
                                }
                            }
                        }
                        // contraseña (redes protegidas). Las redes ya guardadas conectan sin escribirla.
                        RowLayout {
                            visible: wifiSec.pwFor === modelData.ssid
                            Layout.fillWidth: true
                            spacing: 6
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 28; radius: 14
                                color: Qt.rgba(1, 1, 1, 0.06); border.width: 1; border.color: pw.activeFocus ? Theme.strokeHi : Theme.stroke
                                TextInput {
                                    id: pw
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    verticalAlignment: TextInput.AlignVCenter
                                    echoMode: TextInput.Password
                                    color: Theme.text; font.family: Theme.font; font.pixelSize: m.barFs
                                    clip: true
                                    onAccepted: { Quick.connect(modelData.ssid, text); text = ""; wifiSec.pwFor = ""; }
                                    Txt { visible: pw.text === ""; anchors.verticalCenter: parent.verticalCenter; text: "Contraseña (vacía si ya está guardada)"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                                }
                            }
                            Rectangle {
                                Layout.preferredWidth: cn.implicitWidth + 20; Layout.preferredHeight: 28; radius: 14
                                color: cnMa.containsMouse ? Theme.accent : Theme.glassHi
                                Txt { id: cn; anchors.centerIn: parent; text: "Conectar"; font.pixelSize: m.barFsSm }
                                Clickable { id: cnMa; anchors.fill: parent; onClicked: { Quick.connect(modelData.ssid, pw.text); pw.text = ""; wifiSec.pwFor = ""; } }
                            }
                        }
                    }
                }
                Txt {
                    visible: Quick.wifiMessage !== ""
                    Layout.fillWidth: true
                    text: Quick.wifiMessage
                    font.pixelSize: m.barFsSm
                    color: Quick.wifiMessage.indexOf("Error") === 0 ? Theme.danger : Theme.textDim
                    wrapMode: Text.Wrap
                }
            }

            // ---------------------------------------- Bluetooth
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: Quick.btPowered ? "bt" : "btOff"
                title: "Bluetooth"
                available: Quick.btAvailable
                reason: !Quick.ready ? "Leyendo…"
                      : !Quick.btTool ? "BlueZ (bluetoothctl) no está instalado."
                      : "No hay adaptador Bluetooth (o el servicio bluetooth no está activo)."
                status: (Quick.btPowered ? "Activado" : "Desactivado") + (Quick.btName ? " · " + Quick.btName : "")
                trailing: Toggle { checked: Quick.btPowered; onToggled: Quick.setBluetooth(!Quick.btPowered) }
                Txt {
                    visible: Quick.btMessage !== ""
                    Layout.fillWidth: true
                    text: Quick.btMessage
                    font.pixelSize: m.barFsSm; color: Theme.danger; wrapMode: Text.Wrap
                }
            }

            // ---------------------------------------- apariencia (ajustes de SUSEJ)
            QuickSection {
                id: aparSection
                m: qp.m
                Layout.fillWidth: true
                icon: "image"
                title: "Apariencia"
                status: Settings.accent !== "" ? "Acento " + Settings.accents.filter(function (x) { return x.id === Settings.accent; })[0].label.toLowerCase() + " fijo"
                      : !Settings.dynamicColors ? "Tema " + Themes.byId(Settings.theme).name
                      : !Matugen.available ? "Matugen no disponible · tema fijo"
                      : Matugen.busy ? "Calculando colores del fondo…"
                      : Matugen.colors ? "Colores del fondo (Matugen)" : "Colores del fondo: sin paleta aún"
                trailing: Toggle { checked: Settings.dynamicColors; onToggled: Settings.setDynamic(!Settings.dynamicColors) }

                // color de acento: automático (fondo), tema SUSEJ fijo o un color elegido (se recuerda)
                Txt { text: "Color de acento"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Chip { m: qp.m; label: "Automático"; selected: Settings.accent === "" && Settings.dynamicColors; onClicked: Settings.setAccentMode("auto") }
                    Chip { m: qp.m; label: "Tema SUSEJ"; selected: Settings.accent === "" && !Settings.dynamicColors && Settings.theme === "susej"; onClicked: Settings.setAccentMode("susej") }
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: m.compact ? 6 : 8
                    Repeater {
                        model: Settings.accents
                        delegate: Item {
                            id: sw
                            required property var modelData
                            readonly property bool sel: Settings.accent === modelData.id
                            width: m.compact ? 26 : 28; height: width
                            Rectangle {
                                anchors.centerIn: parent
                                width: sw.sel || swMa.containsMouse ? parent.width : parent.width - 6; height: width
                                radius: width / 2
                                color: sw.modelData.hex
                                border.width: sw.sel ? 2 : 1
                                border.color: sw.sel ? "white" : Theme.stroke
                                Behavior on width { NumberAnimation { duration: 120 } }
                                Ico { visible: sw.sel; anchors.centerIn: parent; name: "check"; font.pixelSize: 13; color: "white" }
                            }
                            Clickable { id: swMa; anchors.fill: parent; onClicked: Settings.setAccentMode(sw.modelData.id) }
                        }
                    }
                }
                Txt { text: "Idioma del reloj"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: Settings.langs
                        delegate: Chip { required property var modelData; m: qp.m; label: modelData.label; selected: Settings.clockLang === modelData.id; onClicked: Settings.setClockLang(modelData.id) }
                    }
                }
                Txt { text: "Estilo del reloj"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: Settings.styles
                        delegate: Chip { required property var modelData; m: qp.m; label: modelData.label; selected: Settings.clockStyle === modelData.id; onClicked: Settings.setClockStyle(modelData.id) }
                    }
                }
                Txt { visible: Settings.clockStyle === "geometrico"; text: "Color del reloj"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                Row {
                    visible: Settings.clockStyle === "geometrico"
                    spacing: 6
                    Chip { m: qp.m; label: "Texto"; selected: !Settings.clockAccent; onClicked: Settings.setClockAccent(false) }
                    Chip { m: qp.m; label: "Acento"; selected: Settings.clockAccent; onClicked: Settings.setClockAccent(true) }
                }
                Txt { text: "Posición del reloj"; font.pixelSize: m.barFsSm; color: Theme.textMute }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    ClockPosPicker { id: posPick; pos: Settings.clockPos; onChosen: function (px, py) { Settings.setClockPos(px, py); } }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Txt { Layout.fillWidth: true; text: posPick.nameOf(Settings.clockPos); font.pixelSize: m.barFs; font.weight: Font.DemiBold }
                        Txt { Layout.fillWidth: true; wrapMode: Text.Wrap; text: "También puedes arrastrar el reloj"; font.pixelSize: m.barFsSm; color: Theme.textDim }
                        Btn {
                            text: "Restablecer posición"; fs: m.barFsSm
                            enabled: Settings.clockPos.x !== 0.5 || Settings.clockPos.y !== 0.5
                            onClicked: Settings.setClockPos(0.5, 0.5)
                        }
                    }
                }
            }

            // ---------------------------------------- bloqueo automático
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: "lock"
                title: "Bloqueo automático"
                status: Settings.autoLock === 0 ? "Desactivado" : "Tras " + Settings.autoLock + " minutos sin uso"
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: [0, 5, 10, 30]
                        delegate: Chip { required property int modelData; m: qp.m; label: modelData === 0 ? "Nunca" : modelData + " min"; selected: Settings.autoLock === modelData; onClicked: Settings.setAutoLock(modelData) }
                    }
                }
            }

            // ---------------------------------------- batería
            QuickSection {
                m: qp.m
                Layout.fillWidth: true
                icon: qp.hasBat && qp.bat.state === UPowerDeviceState.Charging ? "batChg" : qp.hasBat ? "bat" : "batNone"
                iconColor: qp.hasBat && qp.bat.percentage < 0.2 ? Theme.danger : "#3ddc84"
                title: "Batería"
                available: qp.hasBat
                reason: "UPower no detecta batería en este equipo."
                status: qp.hasBat ? qp.pct(qp.bat.percentage) + " · " + qp.batState() : ""
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 6
                    radius: 3
                    color: Qt.rgba(1, 1, 1, 0.10)
                    Rectangle {
                        width: parent.width * (qp.hasBat ? Math.max(0, Math.min(1, qp.bat.percentage)) : 0)
                        height: parent.height; radius: 3
                        color: qp.hasBat && qp.bat.percentage < 0.2 ? Theme.danger : "#3ddc84"
                    }
                }
            }
        }
    }
}
