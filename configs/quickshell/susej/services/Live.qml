pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — ¿sesión live? Y catálogo de la app de bienvenida: solo repositorios oficiales
// (core/extra), comprobados con `pacman -Si` el 2026-12-02.
Singleton {
    id: root
    property bool live: Quickshell.env("SUSEJ_DEMO_LIVE") === "1"
    readonly property string scripts: ("" + Qt.resolvedUrl("../scripts/")).replace(/^file:\/\//, "")
    property var installed: ({})
    property bool checked: false

    readonly property var catalog: [
        { name: "Internet", icon: "web", apps: [
            { id: "chromium", name: "Chromium", desc: "Navegador web" },
            { id: "thunderbird", name: "Thunderbird", desc: "Correo y calendario" },
            { id: "telegram-desktop", name: "Telegram", desc: "Mensajería" },
            { id: "discord", name: "Discord", desc: "Voz y chat" },
            { id: "qbittorrent", name: "qBittorrent", desc: "Descargas torrent" } ] },
        { name: "Oficina y estudio", icon: "list", apps: [
            { id: "libreoffice-fresh", extra: ["libreoffice-fresh-es"], name: "LibreOffice", desc: "Documentos, en español" },
            { id: "evince", name: "Evince", desc: "Lector de PDF" },
            { id: "obsidian", name: "Obsidian", desc: "Notas" },
            { id: "keepassxc", name: "KeePassXC", desc: "Contraseñas" } ] },
        { name: "Multimedia y diseño", icon: "music", apps: [
            { id: "vlc", name: "VLC", desc: "Vídeo y música" },
            { id: "gimp", name: "GIMP", desc: "Edición de imágenes" },
            { id: "inkscape", name: "Inkscape", desc: "Dibujo vectorial" },
            { id: "audacity", name: "Audacity", desc: "Edición de audio" },
            { id: "obs-studio", name: "OBS Studio", desc: "Grabar y emitir" },
            { id: "kdenlive", name: "Kdenlive", desc: "Edición de vídeo" } ] },
        { name: "Desarrollo", icon: "code", apps: [
            { id: "code", name: "Code - OSS", desc: "Editor de código" },
            { id: "github-cli", name: "GitHub CLI", desc: "GitHub en la terminal" },
            { id: "nodejs", extra: ["npm"], name: "Node.js", desc: "JavaScript y npm" },
            { id: "docker", name: "Docker", desc: "Contenedores" } ] },
        { name: "Sistema y juegos", icon: "game", apps: [
            { id: "file-roller", name: "File Roller", desc: "Archivos comprimidos" },
            { id: "gparted", name: "GParted", desc: "Particiones" },
            { id: "baobab", name: "Baobab", desc: "Uso del disco" },
            { id: "supertuxkart", name: "SuperTuxKart", desc: "Carreras" },
            { id: "0ad", name: "0 A.D.", desc: "Estrategia" } ] }
    ]
    function check() { if (!q.running) q.running = true; }
    function terminal(title, args) {
        if (Config.isPreview && Quickshell.env("SUSEJ_QS_ACTIONS") !== "1") { console.log("SUSEJ (vista previa) terminal ignorada:", args.join(" ")); return; }
        Quickshell.execDetached(["kitty", "--title", title].concat(args));
    }
    function installApps(ids) {
        var pk = [];
        root.catalog.forEach(function (c) { c.apps.forEach(function (a) { if (ids.indexOf(a.id) >= 0) pk = pk.concat([a.id], a.extra || []); }); });
        if (pk.length) root.terminal("SUSEJ · Instalar programas", [root.scripts + "susej-install-apps"].concat(pk));
    }
    function installSystem() { if (root.live) root.terminal("Instalar SUSEJ", [root.scripts + "susej-install-system"]); }

    Process { running: true; command: ["test", "-d", "/run/archiso"]; onExited: function (code) { if (code === 0) root.live = true; } }
    Process {
        id: q
        command: ["pacman", "-Qq"]
        stdout: StdioCollector { onStreamFinished: { var o = {}; text.split("\n").forEach(function (p) { if (p) o[p] = true; }); root.installed = o; root.checked = true; } }
    }
}
