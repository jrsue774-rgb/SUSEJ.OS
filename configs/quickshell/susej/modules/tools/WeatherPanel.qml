import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// Clima: tiempo actual, previsión de 4 días y cambio de ciudad. Datos de Open-Meteo.
Modal {
    id: we
    icon: "partly"; title: Settings.place.name
    subtitle: Weather.offline ? Weather.failText + (Weather.now ? " · datos de las " + Qt.formatTime(Weather.updated, "HH:mm") : "")
            : Weather.now ? "Actualizado a las " + Qt.formatTime(Weather.updated, "HH:mm") : "Consultando…"
    maxW: 560
    function find(q) { search.text = q; Weather.search(q); }
    function pick(i) { if (Weather.places[i]) { Weather.choose(Weather.places[i]); search.text = ""; } }
    function demoState() { return Settings.place.name + " | " + JSON.stringify(Weather.now) + " | " + Weather.places.length + " ciudades"; }
    header: IconButton { icon: "refresh"; enabled: !Weather.busy; onClicked: Weather.refresh() }

    Empty {
        visible: !Weather.now
        icon: Weather.offline ? "netOff" : "partly"; fs: we.m.fs
        title: Weather.offline ? Weather.failText : "Consultando el clima…"
        text: Weather.offline ? Weather.httpError ? "Open-Meteo contestó con un error. Prueba a actualizar dentro de un rato." : "No se pudo contactar con Open-Meteo. Revisa la red y pulsa actualizar." : ""
    }
    RowLayout {
        visible: !!Weather.now
        Layout.fillWidth: true
        spacing: 16
        Ico { name: Weather.now ? Weather.icon(Weather.now.code, Weather.now.day) : ""; font.pixelSize: we.m.compact ? 56 : 68; color: Theme.accent }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Txt { text: Weather.now ? Math.round(Weather.now.temp) + " °C" : ""; font.pixelSize: we.m.compact ? 34 : 42; font.weight: Font.DemiBold }
            Txt { Layout.fillWidth: true; text: Weather.now ? Weather.text(Weather.now.code) + " · sensación " + Math.round(Weather.now.feels) + " °C" : ""; font.pixelSize: we.m.fs; color: Theme.textDim }
        }
        Column {
            spacing: 6
            Row { spacing: 6; Ico { name: "humidity"; font.pixelSize: we.m.fs + 2; color: Theme.textDim } Txt { text: Weather.now ? Weather.now.hum + " %" : ""; font.pixelSize: we.m.fs } }
            Row { spacing: 6; Ico { name: "wind"; font.pixelSize: we.m.fs + 2; color: Theme.textDim } Txt { text: Weather.now ? Math.round(Weather.now.wind) + " km/h" : ""; font.pixelSize: we.m.fs } }
        }
    }
    RowLayout {
        visible: !!Weather.now
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: Weather.days
            delegate: Rectangle {
                id: day
                required property var modelData
                required property int index
                Layout.fillWidth: true; Layout.preferredWidth: 1
                Layout.preferredHeight: dc.implicitHeight + 20
                radius: we.m.barRadius; color: Qt.rgba(1, 1, 1, 0.05); border.width: 1; border.color: Theme.stroke
                Column {
                    id: dc
                    anchors.centerIn: parent
                    spacing: 4
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: we.m.fsSm; color: Theme.textDim
                        text: { if (day.index === 0) return "Hoy"; var p = day.modelData.date.split("-"), s = Qt.locale("es_ES").dayName(new Date(p[0], p[1] - 1, p[2]).getDay(), Locale.ShortFormat).replace(".", ""); return s.charAt(0).toUpperCase() + s.slice(1); }
                    }
                    Ico { anchors.horizontalCenter: parent.horizontalCenter; name: Weather.icon(day.modelData.code, true); font.pixelSize: 26 }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(day.modelData.max) + "° / " + Math.round(day.modelData.min) + "°"; font.pixelSize: we.m.fsSm + 1; font.weight: Font.DemiBold }
                }
            }
        }
    }
    SearchField {
        id: search
        Layout.fillWidth: true
        fs: we.m.fs
        placeholder: "Cambiar de ciudad (Enter para buscar)"
        onKey: function (k) { if (k === Qt.Key_Return || k === Qt.Key_Enter) Weather.search(text); }
    }
    Txt { visible: Weather.placeMsg !== ""; text: Weather.placeMsg; font.pixelSize: we.m.fsSm; color: Theme.textDim }
    Repeater {
        model: Weather.places
        delegate: Rectangle {
            id: pl
            required property var modelData
            required property int index
            Layout.fillWidth: true; Layout.preferredHeight: 40
            radius: 10; color: pm.containsMouse || activeFocus ? Theme.glassHi : Qt.rgba(1, 1, 1, 0.04)
            activeFocusOnTab: true
            Keys.onReturnPressed: we.pick(index)
            Behavior on color { ColorAnimation { duration: 150 } }
            Row {
                anchors { left: parent.left; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 8
                Ico { anchors.verticalCenter: parent.verticalCenter; name: "pin"; font.pixelSize: 16; color: Theme.accent }
                Txt { text: pl.modelData.name; font.pixelSize: we.m.fs; font.weight: Font.DemiBold }
                Txt { text: pl.modelData.detail; font.pixelSize: we.m.fs; color: Theme.textDim }
            }
            MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: we.pick(pl.index) }
        }
    }
    Txt { Layout.fillWidth: true; text: "Datos meteorológicos de Open-Meteo.com (CC BY 4.0)"; font.pixelSize: we.m.fsSm; color: Theme.textMute }
}
