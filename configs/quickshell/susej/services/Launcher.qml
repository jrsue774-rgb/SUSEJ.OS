pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — lanzador de apps: entradas .desktop instaladas, búsqueda y apps más usadas.
// Abrir/cerrar: botón de apps del dock, Super+D (Hyprland → `qs ipc … call launcher toggle`).
// Usos guardados en ~/.config/susej/launcher.json  ({ "<id>": veces }).
Singleton {
    id: root

    readonly property string stateFile: (Quickshell.env("HOME") || "") + "/.config/susej/launcher.json"
    property var usage: ({})

    // apps visibles, ordenadas por nombre
    readonly property var apps: {
        var list = DesktopEntries.applications.values.filter(function (e) { return !e.noDisplay && e.name !== ""; });
        var seen = {}, out = [];
        for (var i = 0; i < list.length; i++) {
            if (seen[list[i].id]) continue;
            seen[list[i].id] = true;
            out.push(list[i]);
        }
        out.sort(function (a, b) { return a.name.localeCompare(b.name, "es"); });
        return out;
    }

    function norm(s) {
        return ("" + (s || "")).toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
    }

    // puntuación: nombre empieza > palabra del nombre empieza > nombre contiene
    //             > nombre genérico / palabras clave / descripción / id contienen
    function score(e, q) {
        var n = root.norm(e.name);
        if (n.indexOf(q) === 0) return 100;
        if ((" " + n).indexOf(" " + q) >= 0) return 80;
        if (n.indexOf(q) >= 0) return 60;
        if (root.norm(e.genericName).indexOf(q) >= 0) return 40;
        var kw = (e.keywords || []).map(root.norm).join(" ");
        if (kw.indexOf(q) >= 0) return 35;
        if (root.norm(e.id).indexOf(q) >= 0) return 30;
        if (root.norm(e.comment).indexOf(q) >= 0) return 20;
        return 0;
    }

    function search(query) {
        var q = root.norm(query).trim();
        var u = root.usage;
        if (q === "") {
            // sin texto: más usadas primero, luego alfabético
            return root.apps.slice().sort(function (a, b) {
                var d = (u[b.id] || 0) - (u[a.id] || 0);
                return d !== 0 ? d : a.name.localeCompare(b.name, "es");
            });
        }
        var res = [];
        for (var i = 0; i < root.apps.length; i++) {
            var s = root.score(root.apps[i], q);
            if (s > 0) res.push({ e: root.apps[i], s: s + Math.min(15, (u[root.apps[i].id] || 0)) });
        }
        res.sort(function (a, b) { return b.s - a.s || a.e.name.localeCompare(b.e.name, "es"); });
        return res.map(function (r) { return r.e; });
    }

    function launch(e) {
        if (!e) return;
        var u = Object.assign({}, root.usage);
        u[e.id] = (u[e.id] || 0) + 1;
        root.usage = u;
        if (Config.isPreview) { console.log("SUSEJ (vista previa) abrir:", e.id); return; }   // no escribe en $HOME
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s\\n" "$2" > "$1"',
                                 "sh", root.stateFile, JSON.stringify(u)]);
        e.execute();
    }

    FileView {
        path: root.stateFile
        printErrors: false
        onLoaded: { try { root.usage = JSON.parse(text()) || {}; } catch (err) { root.usage = {}; } }
    }

    // atajo de Hyprland (Super+D):  qs ipc -p ~/.config/quickshell/susej call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggle("launcher"); }
        function open(): void { ShellState.panel = "launcher"; }
        function close(): void { if (ShellState.panel === "launcher") ShellState.close(); }
    }
}
