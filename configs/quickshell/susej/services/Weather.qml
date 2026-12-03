pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — clima de Open-Meteo (datos CC BY 4.0, sin clave). Cochabamba por defecto.
// Consulta al arrancar, cada 30 minutos, al recuperar la red o a petición.
// Se envía solo la posición de la ciudad elegida.
Singleton {
    id: root
    property var now: null             // { temp, feels, hum, wind, code, day }
    property var days: []              // [{ date, code, max, min }]
    property bool offline: false       // la última consulta falló
    property bool httpError: false     // …porque el servicio contestó con error (hay red)
    readonly property string failText: httpError ? "El servicio del clima no responde" : "Sin conexión"
    property bool busy: get.running
    property date updated
    property var places: []            // resultados de la búsqueda de ciudad
    property string placeMsg: ""
    readonly property string api: Quickshell.env("SUSEJ_WEATHER_API") || "https://api.open-meteo.com/v1/forecast"

    function text(c) {
        return c === 0 ? "Despejado" : c <= 2 ? "Algo nublado" : c === 3 ? "Nublado" : c <= 48 ? "Niebla" : c <= 57 ? "Llovizna"
             : c <= 65 ? "Lluvia" : c <= 67 ? "Lluvia helada" : c <= 77 ? "Nieve" : c <= 82 ? "Chubascos" : c <= 86 ? "Nevadas" : "Tormenta";
    }
    function icon(c, day) {
        return c === 0 ? (day ? "sunny" : "moon") : c <= 2 ? "partly" : c === 3 ? "cloudy" : c <= 48 ? "fog" : c <= 57 ? "rainy"
             : c <= 67 ? "rainy" : c <= 77 ? "snow" : c <= 82 ? "pouring" : c <= 86 ? "snow" : "storm";
    }
    function refresh() {
        if (get.running) return;
        var p = Settings.place;
        get.command = ["curl", "-fsS", "-m", "15", root.api + "?latitude=" + p.lat + "&longitude=" + p.lon
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto"];
        get.running = true;
    }
    function search(q) {
        if (q.trim() === "" || geo.running) return;
        root.placeMsg = "Buscando…"; root.places = [];
        geo.command = ["curl", "-fsS", "-m", "15", "-G", "--data-urlencode", "name=" + q.trim(), "https://geocoding-api.open-meteo.com/v1/search?count=5&language=es&format=json"];
        geo.running = true;
    }
    function choose(p) { root.places = []; root.placeMsg = ""; root.now = null; root.days = []; Settings.setPlace(p); root.refresh(); }

    Process {
        id: get
        stdout: StdioCollector { id: out }
        onExited: function (code) {
            root.httpError = code === 22 || code === 0;
            try {
                if (code !== 0) throw 1;
                var d = JSON.parse(out.text), c = d.current, y = d.daily;
                root.now = { temp: c.temperature_2m, feels: c.apparent_temperature, hum: c.relative_humidity_2m, wind: c.wind_speed_10m, code: c.weather_code, day: c.is_day === 1 };
                root.days = y.time.slice(0, 4).map(function (t, i) { return { date: t, code: y.weather_code[i], max: y.temperature_2m_max[i], min: y.temperature_2m_min[i] }; });
                root.updated = new Date(); root.offline = false;
            } catch (e) { root.offline = true; }
        }
    }
    Process {
        id: geo
        stdout: StdioCollector { id: gout }
        onExited: function (code) {
            try {
                if (code !== 0) throw 1;
                root.places = (JSON.parse(gout.text).results || []).map(function (r) { return { name: r.name, detail: [r.admin1, r.country].filter(Boolean).join(", "), lat: r.latitude, lon: r.longitude }; });
                root.placeMsg = root.places.length ? "" : "No se encontró esa ciudad";
            } catch (e) { root.placeMsg = code === 0 || code === 22 ? "El buscador de ciudades no responde" : "Sin conexión"; }
        }
    }
    Timer { interval: 30 * 60 * 1000; repeat: true; running: true; onTriggered: root.refresh() }
    Timer { interval: 1500; running: true; onTriggered: root.refresh() }
    Connections { target: Net; function onKindChanged() { if (Net.kind !== "none" && (root.offline || !root.now)) netUp.restart(); } }
    Timer { id: netUp; interval: 4000; onTriggered: root.refresh() }
}
