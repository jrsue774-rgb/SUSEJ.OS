pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.theme

// SUSEJ — notificaciones del sistema (org.freedesktop.Notifications).
// La propia shell es el servidor: avisos emergentes, historial, «No molestar» y
// la campana de la barra comparten este estado. No hace falta Mako ni otro daemon.
// En la vista previa NO se registra (en KDE ese nombre D-Bus es de Plasma);
// allí se usan avisos de demostración (SUSEJ_DEMO=notif…).
//
// Cada entrada del historial es un objeto JS:
//   { uid, appName, appIcon, image, summary, body, urgency (0 baja,1 normal,2 crítica),
//     time (Date), actions: [{ text, ref }], ref (Notification|null) }
Singleton {
    id: root

    property var history: []        // más reciente primero (máx. `maxHistory`)
    property var popups: []         // uids visibles como aviso emergente
    property int unread: 0
    property bool dnd: false        // «No molestar»: sin avisos emergentes (sí se guardan)
    readonly property int maxHistory: 50
    readonly property int maxPopups: 3
    property int _uid: 0

    readonly property string stateFile: (Quickshell.env("HOME") || "") + "/.config/susej/dnd"

    function add(e) {
        e.uid = ++root._uid;
        e.time = new Date();
        root.history = [e].concat(root.history).slice(0, root.maxHistory);
        if (!ShellState.notifsOpen) root.unread++;
        // críticas se muestran aunque esté «No molestar»
        if ((!root.dnd || e.urgency === 2) && !ShellState.notifsOpen) {
            root.popups = [e.uid].concat(root.popups).slice(0, root.maxPopups);
            var ms = e.urgency === 2 ? 0 : (e.timeout > 0 ? e.timeout : 6000);
            if (ms > 0) hideLater.createObject(root, { uid: e.uid, interval: ms });
        }
    }

    function byUid(uid) {
        for (var i = 0; i < root.history.length; i++) if (root.history[i].uid === uid) return root.history[i];
        return null;
    }
    function hidePopup(uid) { root.popups = root.popups.filter(function (u) { return u !== uid; }); }

    // quitar del historial (y cerrar en la app que la envió)
    function remove(uid) {
        var e = root.byUid(uid);
        if (e && e.ref) { try { e.ref.dismiss(); } catch (err) {} }
        root.history = root.history.filter(function (x) { return x.uid !== uid; });
        root.hidePopup(uid);
    }
    function clearAll() {
        for (var i = 0; i < root.history.length; i++) {
            var r = root.history[i].ref;
            if (r) { try { r.dismiss(); } catch (err) {} }
        }
        root.history = [];
        root.popups = [];
    }
    function invoke(uid, action) {
        try { action.ref.invoke(); } catch (err) {}
        root.remove(uid);
    }
    function markRead() { root.unread = 0; }

    function setDnd(v) {
        root.dnd = v;
        if (v) root.popups = root.popups.filter(function (u) { var e = root.byUid(u); return e && e.urgency === 2; });
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s\\n" "$2" > "$1"',
                                 "sh", root.stateFile, v ? "1" : "0"]);
    }

    function ago(d) {
        var s = Math.floor((Date.now() - d.getTime()) / 1000);
        if (s < 60) return "ahora";
        if (s < 3600) return "hace " + Math.floor(s / 60) + " min";
        return Qt.formatTime(d, Config.use24h ? "HH:mm" : "h:mm AP");
    }
    // reloj para refrescar los «hace X min»
    property date now: new Date()
    Timer { interval: 30000; running: root.history.length > 0; repeat: true; onTriggered: root.now = new Date() }

    Component {
        id: hideLater
        Timer {
            property int uid
            running: true
            onTriggered: { root.hidePopup(uid); destroy(); }
        }
    }

    FileView {
        path: root.stateFile
        printErrors: false
        onLoaded: root.dnd = text().trim() === "1"
    }

    // al abrir el centro: todo leído y sin avisos emergentes
    Connections {
        target: ShellState
        function onPanelChanged() { if (ShellState.notifsOpen) { root.markRead(); root.popups = []; } }
    }

    // ---------------------------------------------------------------- servidor real
    // SUSEJ_NOTIF_SERVER=1 lo fuerza en la vista previa (solo para pruebas en un bus
    // D-Bus privado: dbus-run-session; nunca en la sesión de KDE).
    LazyLoader {
        active: !Config.isPreview || Quickshell.env("SUSEJ_NOTIF_SERVER") === "1"
        NotificationServer {
            keepOnReload: false
            bodySupported: true
            bodyMarkupSupported: false
            actionsSupported: true
            imageSupported: true
            persistenceSupported: true
            onNotification: function (n) {
                n.tracked = true;
                var e = {
                    appName: n.appName || "Sistema",
                    appIcon: n.appIcon || n.desktopEntry || "",
                    image: n.image || "",
                    summary: n.summary || "",
                    body: n.body || "",
                    urgency: n.urgency === NotificationUrgency.Critical ? 2 : n.urgency === NotificationUrgency.Low ? 0 : 1,
                    timeout: n.expireTimeout > 0 ? n.expireTimeout * 1000 : 0,
                    actions: n.actions.map(function (a) { return { text: a.text, ref: a }; }),
                    ref: n
                };
                // si la app la cierra, queda en el historial pero sin acciones
                n.closed.connect(function () { e.ref = null; e.actions = []; root.history = root.history.slice(); });
                if (n.transient) { n.tracked = false; e.ref = null; }
                root.add(e);
            }
        }
    }

    // ---------------------------------------------------------------- demostración (vista previa)
    function demo() {
        root.add({ appName: "Firefox", appIcon: "firefox", image: "", summary: "Descarga completada",
                   body: "susej-2026.12.01-shell2-x86_64.iso (2,0 GB) se guardó en Descargas.", urgency: 1, timeout: 0,
                   actions: [{ text: "Abrir carpeta", ref: null }], ref: null });
        root.add({ appName: "SUSEJ", appIcon: "", image: "", summary: "Batería baja",
                   body: "Queda un 9 %. Conecta el cargador.", urgency: 2, timeout: 0, actions: [], ref: null });
        root.add({ appName: "Kitty", appIcon: "kitty", image: "", summary: "Compilación terminada",
                   body: "mkarchiso terminó sin errores en 12 min.", urgency: 1, timeout: 0, actions: [], ref: null });
    }
}
