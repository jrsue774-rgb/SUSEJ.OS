pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — capturas y grabación. La grabación es un proceso hijo de la shell: su estado se
// sabe sin sondeos y se detiene con SIGINT (wf-recorder cierra bien el vídeo).
Singleton {
    id: root
    readonly property string script: ("" + Qt.resolvedUrl("../scripts/susej-capture")).replace(/^file:\/\//, "")
    readonly property bool dryRun: Config.isPreview && Quickshell.env("SUSEJ_QS_ACTIONS") !== "1"
    property bool recording: false
    property string file: ""
    property int seconds: 0
    property string _mode: ""

    function run(mode) {
        if (mode === "stop") return root.stop();
        ShellState.close();
        if (root.dryRun) { console.log("SUSEJ (vista previa) captura ignorada:", mode); return; }
        root._mode = mode;
        wait.restart();                    // deja que el panel desaparezca antes de capturar
    }
    function stop() { if (rec.running) rec.signal(2); }
    function toggleRec() { if (rec.running) root.stop(); else root.run("rec-full"); }

    Timer {
        id: wait
        interval: 350
        onTriggered: {
            if (root._mode.indexOf("rec-") !== 0) Quickshell.execDetached([root.script, root._mode]);
            else if (!rec.running) { rec.command = [root.script, root._mode]; rec.running = true; }
        }
    }
    Process {
        id: rec
        stdout: SplitParser { onRead: function (l) { if (l.indexOf("REC ") === 0) { root.file = l.slice(4); root.seconds = 0; root.recording = true; } } }
        onExited: function (code) {
            if (root.recording) {
                var ok = root.seconds > 0 && (code === 0 || code === 130);
                Quickshell.execDetached(["notify-send", "-a", "SUSEJ"].concat(ok ? ["Grabación guardada", root.file] : ["-u", "critical", "La grabación falló", "wf-recorder terminó con el código " + code]));
            }
            root.recording = false;
        }
    }
    Timer { interval: 1000; repeat: true; running: root.recording; onTriggered: root.seconds++ }
    IpcHandler {
        target: "capture"
        function run(mode: string): void { root.run(mode); }
        function record(): void { root.toggleRec(); }
    }
}
