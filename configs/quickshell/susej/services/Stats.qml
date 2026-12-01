pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// SUSEJ — métricas reales del sistema leídas de /proc y /sys.
// Derivado de MC-shell services/Stats.qml (MIT, © 2026 MC-shell contributors).
// Un solo proceso cada `interval` ms; un valor < 0 significa «no disponible».
Singleton {
    id: root

    property int interval: 2000
    property bool ready: false

    property real cpu: 0            // 0..1
    property real cpuGhz: -1
    property real mem: 0            // 0..1
    property real memUsed: 0        // GiB
    property real memTotal: 0       // GiB
    property real temp: -1          // °C de la CPU; -1 = sin sensor
    property real diskUsed: 0       // GiB (/)
    property real diskTotal: 0
    property real netRx: 0          // bytes/s
    property real netTx: 0

    // historial para gráficas (últimas 40 muestras, 0..1)
    property var cpuHist: []
    property var memHist: []
    property var netHist: []        // bytes/s (rx + tx)

    // --- detalle: solo se consulta mientras el monitor está visible (`detail`)
    property int detailUsers: 0     // paneles visibles que necesitan el detalle
    readonly property bool detail: detailUsers > 0
    property string gpuDriver: ""   // vacío = sin GPU detectada
    property real gpu: -1           // 0..1; -1 = el driver no expone uso
    property real gpuMhz: -1
    property real gpuTemp: -1
    property var gpuHist: []
    property var procs: []          // [{ name, cpu, mem }]
    property int cores: 0

    property var _prevTotal: -1
    property var _prevIdle: -1
    property var _prevRx: -1
    property var _prevTx: -1
    property var _prevT: -1

    function rateText(bps) {
        if (bps < 1024) return Math.round(bps) + " B/s";
        if (bps < 1048576) return (bps / 1024).toFixed(1) + " KB/s";
        return (bps / 1048576).toFixed(1) + " MB/s";
    }

    function _push(arr, v) {
        var a = arr.slice(-39);
        a.push(v);
        return a;
    }

    function parse(raw) {
        var p = (raw || "").split("@@");
        if (p.length < 6) return;

        // /proc/stat (línea agregada «cpu»)
        var f = (p[0] || "").trim().split("\n")[0].split(/\s+/);
        if (f.length > 4) {
            var total = 0;
            for (var i = 1; i < f.length; i++) total += parseInt(f[i], 10) || 0;
            var idle = (parseInt(f[4], 10) || 0) + (parseInt(f[5], 10) || 0);
            if (root._prevTotal >= 0 && total > root._prevTotal)
                root.cpu = Math.max(0, Math.min(1, 1 - (idle - root._prevIdle) / (total - root._prevTotal)));
            root._prevTotal = total;
            root._prevIdle = idle;
        }

        // /proc/meminfo
        var t = /MemTotal:\s+(\d+)/.exec(p[1]), a = /MemAvailable:\s+(\d+)/.exec(p[1]);
        if (t && a) {
            var tk = parseInt(t[1], 10), ak = parseInt(a[1], 10);
            root.memTotal = tk / 1048576;
            root.memUsed = (tk - ak) / 1048576;
            root.mem = tk > 0 ? (tk - ak) / tk : 0;
        }

        // temperatura en miligrados (vacío si no hay sensor)
        var mt = parseInt((p[2] || "").trim(), 10);
        root.temp = isNaN(mt) ? -1 : mt / 1000;

        // frecuencia media en kHz
        var khz = parseInt((p[3] || "").trim(), 10);
        root.cpuGhz = isNaN(khz) ? -1 : khz / 1e6;

        // df -B1 /
        var df = (p[4] || "").trim().split(/\s+/);
        if (df.length >= 3) {
            root.diskTotal = (parseFloat(df[1]) || 0) / 1073741824;
            root.diskUsed = (parseFloat(df[2]) || 0) / 1073741824;
        }

        // /proc/net/dev (suma de interfaces menos lo)
        var rx = 0, tx = 0;
        var lines = (p[5] || "").split("\n");
        for (var n = 0; n < lines.length; n++) {
            var mm = lines[n].match(/^\s*([^:]+):\s*(.*)$/);
            if (!mm || mm[1].trim() === "lo") continue;
            var fl = mm[2].trim().split(/\s+/);
            if (fl.length < 9) continue;
            rx += parseInt(fl[0], 10) || 0;
            tx += parseInt(fl[8], 10) || 0;
        }
        var now = Date.now();
        if (root._prevT > 0) {
            var dt = Math.max(0.001, (now - root._prevT) / 1000);
            root.netRx = Math.max(0, (rx - root._prevRx) / dt);
            root.netTx = Math.max(0, (tx - root._prevTx) / dt);
        }
        root._prevRx = rx; root._prevTx = tx; root._prevT = now;

        root.netHist = _push(root.netHist, root.netRx + root.netTx);
        root.cpuHist = _push(root.cpuHist, root.cpu);
        root.memHist = _push(root.memHist, root.mem);
        root.ready = true;
    }

    // Sensor de CPU: coretemp/k10temp/zenpower (hwmon) → x86_pkg_temp → acpitz.
    readonly property string _tempCmd: "for h in /sys/class/hwmon/hwmon*; do case $(cat $h/name 2>/dev/null) in coretemp|k10temp|zenpower|cpu_thermal) cat $h/temp1_input 2>/dev/null && exit;; esac; done; "
        + "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type 2>/dev/null)\" = x86_pkg_temp ] && cat $z/temp && exit; done; "
        + "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type 2>/dev/null)\" = acpitz ] && cat $z/temp && exit; done"

    property Process _sampler: Process {
        command: ["sh", "-c",
            "head -1 /proc/stat; echo @@; cat /proc/meminfo; echo @@; (" + root._tempCmd + "); echo @@; "
            + "awk '{s+=$1;n++} END{if(n)printf \"%d\", s/n}' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null; echo @@; "
            + "df -B1 / | tail -1; echo @@; cat /proc/net/dev"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    function parseDetail(raw) {
        var p = (raw || "").split("@@");
        // GPU: driver|uso%|MHz|m°C (campos vacíos = no disponible)
        var g = (p[0] || "").trim().split("|");
        root.gpuDriver = g[0] || "";
        var busy = parseInt(g[1], 10), mhz = parseInt(g[2], 10), gt = parseInt(g[3], 10);
        root.gpu = isNaN(busy) ? -1 : busy / 100;
        root.gpuMhz = isNaN(mhz) ? -1 : mhz;
        root.gpuTemp = isNaN(gt) ? -1 : gt / 1000;
        if (root.gpu >= 0) root.gpuHist = _push(root.gpuHist, root.gpu);
        // procesos con más CPU (ps)
        var rows = (p[1] || "").trim().split("\n"), list = [];
        for (var r = 0; r < rows.length && list.length < 5; r++) {
            var c = rows[r].trim().split(/\s+/);
            if (c.length >= 3) list.push({ name: c[0], cpu: parseFloat(c[1]) || 0, mem: parseFloat(c[2]) || 0 });
        }
        root.procs = list;
        root.cores = parseInt((p[2] || "").trim(), 10) || 0;
    }

    // AMD: gpu_busy_percent + pp_dpm_sclk; Intel i915/xe: frecuencia (el uso requiere
    // root/perf → no disponible); temperatura por hwmon del dispositivo.
    readonly property string _gpuCmd: "for c in /sys/class/drm/card[0-9]; do d=$c/device; [ -e $d/driver ] || continue; "
        + "drv=$(basename $(readlink $d/driver)); busy=$(cat $d/gpu_busy_percent 2>/dev/null); "
        + "mhz=$(cat $c/gt_act_freq_mhz $c/device/tile0/gt0/freq0/act_freq 2>/dev/null | head -1); "
        + "[ -z \"$mhz\" ] && mhz=$(grep '\\*' $d/pp_dpm_sclk 2>/dev/null | grep -o '[0-9]*Mhz' | tr -d Mhz); "
        + "t=$(cat $d/hwmon/hwmon*/temp1_input 2>/dev/null | head -1); echo \"$drv|$busy|$mhz|$t\"; exit; done"

    property Process _detailProc: Process {
        command: ["sh", "-c", "(" + root._gpuCmd + "); echo @@; ps -eo comm,%cpu,%mem --no-headers --sort=-%cpu | head -5; echo @@; nproc"]
        stdout: StdioCollector { onStreamFinished: root.parseDetail(text) }
    }
    property Timer _detailPoll: Timer {
        interval: root.interval
        running: root.detail
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!root._detailProc.running) root._detailProc.running = true
    }

    property Timer _poll: Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!root._sampler.running) root._sampler.running = true
    }
}
