pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — espectro de audio. Un único proceso cava, vivo solo mientras suena música
// Y el panel multimedia está abierto.
Singleton {
    id: root
    readonly property int bars: 32
    property var levels: []            // 0..1
    property bool available: true
    readonly property bool wanted: ShellState.panel === "media" && Media.playing
    onWantedChanged: if (!wanted) levels = []

    Process {
        running: root.wanted && root.available
        command: ["cava", "-p", ("" + Qt.resolvedUrl("../assets/cava.conf")).replace(/^file:\/\//, "")]
        stdout: SplitParser {
            onRead: function (line) {
                var v = line.split(";").filter(function (x) { return x !== ""; });
                if (v.length >= root.bars) root.levels = v.map(function (x) { return Math.min(1, parseInt(x) / 100 || 0); });
            }
        }
    }
    Process {
        running: ShellState.panel === "media"
        command: ["sh", "-c", "command -v cava"]
        onExited: function (code) { root.available = code === 0; }
    }
}
