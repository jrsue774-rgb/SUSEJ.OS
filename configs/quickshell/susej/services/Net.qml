pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// SUSEJ — estado de red real vía NetworkManager (nmcli). Sin nmcli → «desconocido».
Singleton {
    id: root

    property string kind: "none"     // "wifi" | "ethernet" | "none" | "unknown"
    property string name: ""         // SSID o nombre de la conexión
    property int signal: -1          // 0..100 (solo Wi-Fi)

    property Process _proc: Process {
        command: ["sh", "-c", "command -v nmcli >/dev/null || { echo unknown; exit; }; "
            + "nmcli -t -f TYPE,STATE,CONNECTION device | awk -F: '$2==\"connected\"{print $1\":\"$3; exit}'; echo @@; "
            + "nmcli -t -f ACTIVE,SIGNAL device wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var t = text.trim();
                if (t === "unknown") { root.kind = "unknown"; return; }
                var parts = t.split("@@");
                var dev = (parts[0] || "").trim();
                if (dev === "") { root.kind = "none"; root.name = ""; root.signal = -1; return; }
                var i = dev.indexOf(":");
                var type = dev.slice(0, i);
                root.name = dev.slice(i + 1);
                root.kind = type === "wifi" ? "wifi" : (type === "ethernet" ? "ethernet" : type);
                var s = parseInt((parts[1] || "").trim(), 10);
                root.signal = isNaN(s) ? -1 : s;
            }
        }
    }

    property Timer _poll: Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!root._proc.running) root._proc.running = true
    }
}
