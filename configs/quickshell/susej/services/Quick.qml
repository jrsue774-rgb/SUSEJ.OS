pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — controles rápidos: volumen (wpctl), brillo (brightnessctl), Wi-Fi (nmcli)
// y Bluetooth (bluetoothctl). La batería se lee de UPower directamente en el panel.
//
// Todo dato sale de una herramienta real; si la herramienta o el hardware no existen,
// `xxxAvailable` es false y la interfaz dice «No disponible» (nunca valores inventados).
// Solo se consulta mientras el panel está abierto (cada 3 s y tras cada acción).
//
// Vista previa (KDE): se LEEN datos reales, pero las acciones que cambian algo solo se
// registran, para no tocar el audio/red de la sesión de desarrollo.
// SUSEJ_QS_ACTIONS=1 las ejecuta de verdad.
Singleton {
    id: root

    readonly property bool dryRun: Config.isPreview && Quickshell.env("SUSEJ_QS_ACTIONS") !== "1"
    property bool ready: false              // primera lectura terminada

    // volumen
    property bool volAvailable: false
    property real volume: 0                 // 0..1 (puede pasar de 1 si otra app lo subió)
    property bool muted: false
    property bool pwRunning: false          // proceso pipewire en marcha
    property bool wpRunning: false          // proceso wireplumber en marcha
    property int sinks: 0                   // salidas de audio que ve PipeWire
    // brillo
    property bool briAvailable: false
    property int brightness: 0              // %
    property string briDevice: ""
    // Wi-Fi
    property bool nmAvailable: false        // nmcli presente
    property bool wifiAvailable: false      // hay adaptador Wi-Fi
    property bool wifiEnabled: false
    property var networks: []               // [{ ssid, signal, secure, active }]
    property string wifiMessage: ""         // resultado de la última conexión
    property bool wifiBusy: false
    // Bluetooth
    property bool btTool: false             // bluetoothctl presente
    property bool btAvailable: false        // hay controlador
    property bool btPowered: false
    property string btName: ""
    property string btMessage: ""

    readonly property bool active: ShellState.quickOpen
    onActiveChanged: if (active) root.refresh()

    function refresh() { reader.running = false; reader.running = true; }
    function refreshSoon() { soon.restart(); }
    Timer { id: soon; interval: 500; onTriggered: root.refresh() }
    Timer { interval: 3000; repeat: true; running: root.active; onTriggered: root.refresh() }

    // lectura: un solo proceso, una línea por dato con prefijo
    Process {
        id: reader
        command: ["sh", "-c", `
            v=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) && echo "VOL:$v" || echo "VOL:NA"
            pgrep -x pipewire >/dev/null && echo "PWR:1" || echo "PWR:0"
            pgrep -x wireplumber >/dev/null && echo "WPR:1" || echo "WPR:0"
            echo "SNK:$(wpctl status 2>/dev/null | awk '/Sinks:/{f=1;next} /Sources:|Filters:|Streams:/{f=0} f && /[0-9]+\./{c++} END{print c+0}')"
            b=$(brightnessctl -m -c backlight 2>/dev/null | head -n1) && [ -n "$b" ] && echo "BRI:$b" || echo "BRI:NA"
            if command -v nmcli >/dev/null 2>&1; then
                echo "NM:1"
                echo "WDEV:$(nmcli -t -f TYPE device 2>/dev/null | grep -cx wifi)"
                echo "WRAD:$(nmcli radio wifi 2>/dev/null)"
                nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan no 2>/dev/null | sed 's/^/NET:/'
            else echo "NM:0"; fi
            if command -v bluetoothctl >/dev/null 2>&1; then
                echo "BTT:1"
                s=$(timeout 3 bluetoothctl show 2>/dev/null)
                case "$s" in Controller*) echo "BTC:1";; *) echo "BTC:0";; esac
                echo "$s" | sed -n 's/^[[:space:]]*Powered: \\(.*\\)/BTP:\\1/p'
                echo "$s" | sed -n 's/^[[:space:]]*Alias: \\(.*\\)/BTN:\\1/p' | head -n1
            else echo "BTT:0"; fi
        `]
        stdout: StdioCollector { onStreamFinished: root._parse(text) }
    }

    function _parse(out) {
        var lines = out.split("\n"), nets = [], seen = {};
        var bt = { tool: false, ctl: false, pow: false, name: "" };
        var nm = false, wdev = 0, wrad = false;
        for (var i = 0; i < lines.length; i++) {
            var l = lines[i], k = l.slice(0, l.indexOf(":")), v = l.slice(l.indexOf(":") + 1);
            if (k === "VOL") {
                // «Volume: 0.45» o «Volume: 0.45 [MUTED]»
                var mm = /Volume:\s*([0-9.]+)(\s*\[MUTED\])?/.exec(v);
                root.volAvailable = !!mm;
                if (mm) { root.volume = parseFloat(mm[1]); root.muted = !!mm[2]; }
            } else if (k === "PWR") root.pwRunning = v === "1";
            else if (k === "WPR") root.wpRunning = v === "1";
            else if (k === "SNK") root.sinks = parseInt(v) || 0;
            else if (k === "BRI") {
                // «intel_backlight,backlight,12000,50%,24000»
                var f = v.split(",");
                root.briAvailable = v !== "NA" && f.length >= 4;
                if (root.briAvailable) { root.briDevice = f[0]; root.brightness = parseInt(f[3]); }
            } else if (k === "NM") nm = v === "1";
            else if (k === "WDEV") wdev = parseInt(v) || 0;
            else if (k === "WRAD") wrad = v.trim() === "enabled";
            else if (k === "NET") {
                // IN-USE:SIGNAL:SECURITY:SSID  (SSID al final; nmcli escapa «:» como «\:»)
                var p1 = v.indexOf(":"), p2 = v.indexOf(":", p1 + 1), p3 = v.indexOf(":", p2 + 1);
                if (p3 < 0) continue;
                var ssid = v.slice(p3 + 1).replace(/\\:/g, ":");
                if (ssid === "" || seen[ssid]) continue;      // ocultas y duplicadas (varios AP)
                seen[ssid] = true;
                var sec = v.slice(p2 + 1, p3);
                nets.push({ ssid: ssid, signal: parseInt(v.slice(p1 + 1, p2)) || 0,
                            secure: sec !== "" && sec !== "--", active: v.slice(0, p1) === "*" });
            }
            else if (k === "BTT") bt.tool = v === "1";
            else if (k === "BTC") bt.ctl = v === "1";
            else if (k === "BTP") bt.pow = v.trim() === "yes";
            else if (k === "BTN") bt.name = v.trim();
        }
        nets.sort(function (a, b) { return (b.active - a.active) || (b.signal - a.signal); });
        root.nmAvailable = nm;
        root.wifiAvailable = nm && wdev > 0;
        root.wifiEnabled = wrad;
        root.networks = root.wifiAvailable && wrad ? nets : [];
        root.btTool = bt.tool; root.btAvailable = bt.tool && bt.ctl; root.btPowered = bt.pow; root.btName = bt.name;
        root.ready = true;
    }

    // ------------------------------------------------------------ acciones
    function _run(cmd) {
        if (root.dryRun) { console.log("SUSEJ (vista previa) acción ignorada:", cmd.join(" ")); return false; }
        Quickshell.execDetached(cmd);
        root.refreshSoon();
        return true;
    }

    function setVolume(v) {
        v = Math.max(0, Math.min(1, v));
        root.volume = v;                                    // respuesta inmediata en la interfaz
        root._run(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", v.toFixed(2)]);
    }
    function toggleMute() {
        root.muted = !root.muted;
        root._run(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
    }
    function setBrightness(p) {
        p = Math.max(1, Math.min(100, Math.round(p)));      // nunca 0 %: pantalla negra
        root.brightness = p;
        root._run(["brightnessctl", "-q", "-c", "backlight", "set", p + "%"]);
    }
    function setWifi(on) {
        root.wifiEnabled = on;
        if (!on) root.networks = [];
        root._run(["nmcli", "radio", "wifi", on ? "on" : "off"]);
    }
    function rescan() { root._run(["nmcli", "device", "wifi", "rescan"]); }
    function disconnect(ssid) { root._run(["nmcli", "connection", "down", "id", ssid]); }

    // conectar: muestra el resultado real de nmcli (p. ej. contraseña incorrecta)
    function connect(ssid, password) {
        var cmd = ["nmcli", "device", "wifi", "connect", ssid];
        if (password) cmd = cmd.concat(["password", password]);
        if (root.dryRun) { console.log("SUSEJ (vista previa) acción ignorada: nmcli device wifi connect", ssid); return; }
        root.wifiBusy = true;
        root.wifiMessage = "Conectando a " + ssid + "…";
        connector.command = cmd;
        connector.running = true;
    }
    Process {
        id: connector
        stdout: StdioCollector { id: connOut }
        stderr: StdioCollector { id: connErr }
        onExited: function (code) {
            root.wifiBusy = false;
            root.wifiMessage = code === 0 ? "Conectado"
                             : ("Error: " + (connErr.text || connOut.text || "no se pudo conectar").trim().split("\n").pop());
            root.refreshSoon();
        }
    }

    function setBluetooth(on) {
        root.btPowered = on;
        if (root.dryRun) { console.log("SUSEJ (vista previa) acción ignorada: bluetoothctl power", on ? "on" : "off"); return; }
        // si el adaptador está bloqueado por rfkill, encenderlo falla: se desbloquea antes
        btProc.command = ["sh", "-c", (on ? "rfkill unblock bluetooth 2>/dev/null; " : "") + "bluetoothctl power " + (on ? "on" : "off")];
        btProc.running = true;
    }
    Process {
        id: btProc
        stdout: StdioCollector { id: btOut }
        onExited: function (code) {
            root.btMessage = /succeeded/.test(btOut.text) ? "" : (btOut.text.trim().split("\n").pop() || "");
            root.refreshSoon();
        }
    }
}
