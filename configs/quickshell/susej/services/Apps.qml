pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.theme

// SUSEJ — apps del dock: resuelve entradas .desktop instaladas, ventanas abiertas
// (Hyprland) y acciones internas. Nada decorativo: si no existe, no se muestra.
Singleton {
    id: root

    readonly property bool hypr: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "") !== ""

    function entry(ids) {
        for (var i = 0; i < ids.length; i++) {
            var e = DesktopEntries.byId(ids[i]);
            if (e) return e;
        }
        return null;
    }

    // huecos → [{ key, entry|null, action|"", label, glyph }]
    function resolve(slots) {
        // dependencia explícita: se recalcula cuando se cargan/cambian las entradas .desktop
        var _apps = DesktopEntries.applications.values;
        var out = [];
        for (var i = 0; i < slots.length; i++) {
            var s = slots[i];
            if (s.action) {
                if (s.action === "launcher" && !root.hasLauncher) continue;
                out.push({ key: s.action, entry: null, action: s.action, label: s.label || root.actionLabel(s.action), glyph: root.actionGlyph(s.action) });
            } else {
                var e = root.entry(s.apps);
                if (e) out.push({ key: e.id, entry: e, action: "", label: s.label || e.name, glyph: "" });
            }
        }
        return out;
    }

    function actionLabel(a) {
        return ({ launcher: "Aplicaciones", trash: "Papelera", home: "Inicio", power: "Energía" })[a] || a;
    }
    function actionGlyph(a) {
        return ({ launcher: "apps", trash: "trash", home: "home", power: "power" })[a] || "apps";
    }

    // ventanas abiertas (solo Hyprland): [{ address, cls, title, workspace }]
    readonly property var windows: {
        if (!hypr) return [];
        var list = Hyprland.toplevels.values, out = [];
        for (var i = 0; i < list.length; i++) {
            var w = list[i], o = w.lastIpcObject || {};
            out.push({ address: w.address, cls: ("" + (o["class"] || "")).toLowerCase(), title: w.title });
        }
        return out;
    }

    function windowsOf(e) {
        if (!e) return [];
        var id = e.id.toLowerCase(), wm = (e.startupClass || "").toLowerCase();
        return root.windows.filter(function (w) {
            return w.cls !== "" && (w.cls === id || w.cls === wm || id.endsWith("." + w.cls));
        });
    }

    // ventanas de un hueco del dock (app con .desktop o app abierta sin él)
    function windowsOfItem(item) {
        if (!item) return [];
        if (item.entry) return root.windowsOf(item.entry);
        if (item.cls) return root.windows.filter(function (w) { return w.cls === item.cls; });
        return [];
    }

    function _addr(w) {
        var a = ("" + w.address);
        return a.indexOf("0x") === 0 ? a : "0x" + a;
    }
    function focusWindow(w) {
        Hyprland.dispatch("hl.dsp.focus({window=hl.get_window(\"address:" + root._addr(w) + "\")})");
    }
    // cerrar todas las ventanas de la app: enfocar cada una y cerrarla (como Super+Q)
    function closeItem(item) {
        if (Config.isPreview) { console.log("SUSEJ (vista previa) cerrar ignorado:", item.label); return; }
        var ws = root.windowsOfItem(item);
        for (var i = 0; i < ws.length; i++) {
            root.focusWindow(ws[i]);
            Hyprland.dispatch("hl.dsp.window.close()");
        }
    }
    function newWindow(item) {
        if (item && item.entry) item.entry.execute();
    }

    // apps abiertas que no están en el dock
    function extraRunning(pinnedEntries) {
        var seen = {}, out = [];
        for (var i = 0; i < pinnedEntries.length; i++) if (pinnedEntries[i]) seen[pinnedEntries[i].id.toLowerCase()] = true;
        for (var j = 0; j < root.windows.length; j++) {
            var w = root.windows[j];
            if (w.cls === "") continue;
            var e = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(w.cls) : DesktopEntries.byId(w.cls);
            var k = e ? e.id.toLowerCase() : w.cls;
            if (seen[k]) continue;
            seen[k] = true;
            out.push({ key: k, entry: e, action: "", label: e ? e.name : w.title, glyph: "", cls: w.cls });
        }
        return out;
    }

    // clic: si la app tiene ventana → enfocarla; si no → lanzarla
    function activate(item) {
        if (item.action) return root.runAction(item.action);
        var ws = root.windowsOfItem(item);
        if (ws.length > 0) root.focusWindow(ws[0]);
        else if (item.entry) item.entry.execute();
    }

    signal launcherRequested()
    // se decide aquí, una sola vez: si lo hiciera cada dock, con dos pantallas el menú se
    // abriría y se cerraría en el mismo clic
    function powerRequested() { ShellState.toggle("power"); }

    function runAction(a) {
        if (a === "launcher") root.launcherRequested();
        else if (a === "power") root.powerRequested();
        else if (a === "trash") Quickshell.execDetached(["gio", "open", "trash:///"]);
        else if (a === "home") Quickshell.execDetached(["gio", "open", Quickshell.env("HOME") || "/"]);     // carpeta personal
    }

    // Lanzador propio de SUSEJ (services/Launcher + modules/launcher)
    readonly property bool hasLauncher: true
    onLauncherRequested: ShellState.toggle("launcher")
}
