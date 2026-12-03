pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// SUSEJ — reproductor activo vía MPRIS (Spotify, Firefox, mpv, VLC…).
// Prioriza el que está sonando; si ninguno suena, el primero disponible.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: {
        var list = root.players;
        for (var i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i];
        return list.length > 0 ? list[0] : null;
    }
    readonly property bool active: player !== null
    readonly property bool playing: active && player.isPlaying
    readonly property string title: active ? (player.trackTitle || "Sin título") : ""
    readonly property string artist: active ? (player.trackArtist || player.identity || "") : ""
    readonly property string art: active ? (player.trackArtUrl || "") : ""

    readonly property real length: active && player.lengthSupported ? player.length : 0
    readonly property real position: active && player.positionSupported ? player.position : 0

    function seek(s)  { if (active && player.canSeek) player.position = s; }
    function toggle() { if (active && player.canTogglePlaying) player.togglePlaying(); }
    function next()   { if (active && player.canGoNext) player.next(); }
    function prev()   { if (active && player.canGoPrevious) player.previous(); }
}
