import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// Historial del portapapeles (Super+V): buscar, ↑ ↓ y Enter para volver a copiar, borrar uno o todo.
Modal {
    id: cb
    icon: "clipboard"; title: "Portapapeles"
    subtitle: Clip.items.length === 0 ? "Historial de lo que copias" : Clip.items.length + (Clip.items.length === 1 ? " elemento" : " elementos") + " (máximo 50)"
    maxW: 600
    property int cur: 0
    property bool confirmWipe: false
    readonly property var results: {
        var q = Launcher.norm(search.text).trim();
        return q === "" ? Clip.items : Clip.items.filter(function (i) { return Launcher.norm(i.text).indexOf(q) >= 0; });
    }
    onResultsChanged: cur = Math.min(cur, Math.max(0, results.length - 1))
    Component.onCompleted: { Clip.refresh(); Qt.callLater(search.grab); }
    function pick(i) { if (results[i]) { Clip.copy(results[i].id); closeRequested(); } }
    function find(t) { search.text = t; }
    function move(d) {
        cur = Math.max(0, Math.min(results.length - 1, cur + d));
        var it = rep.itemAt(cur); if (!it) return;
        var y = it.y + listCol.y;
        if (y < flick.contentY) flick.contentY = y;
        else if (y + it.height > flick.contentY + flick.height) flick.contentY = y + it.height - flick.height;
    }
    function demoState() { return results.length + " resultados, elegido: " + (results[cur] ? results[cur].text : "-"); }
    function wipe() { if (confirmWipe) { Clip.wipe(); confirmWipe = false; } else confirmWipe = true; }
    Timer { running: cb.confirmWipe; interval: 4000; onTriggered: cb.confirmWipe = false }

    header: Btn { visible: Clip.items.length > 0; fs: cb.m.fsSm; kind: cb.confirmWipe ? "danger" : "normal"; icon: "delete"; text: cb.confirmWipe ? "¿Borrar todo?" : "Borrar todo"; onClicked: cb.wipe() }

    SearchField {
        id: search
        visible: Clip.available && Clip.items.length > 0
        Layout.fillWidth: true
        fs: cb.m.fs
        placeholder: "Buscar en el historial…"
        onKey: function (k) { if (k === Qt.Key_Up) cb.move(-1); else if (k === Qt.Key_Down) cb.move(1); else cb.pick(cb.cur); }
    }
    Empty {
        visible: Clip.loaded && cb.results.length === 0
        icon: Clip.available ? "clipboard" : "alert"; fs: cb.m.fs
        title: !Clip.available ? "Portapapeles no disponible" : search.text !== "" ? "Nada coincide con «" + search.text + "»" : "El historial está vacío"
        text: !Clip.available ? "Faltan los programas cliphist o wl-clipboard." : search.text !== "" ? "" : "Copia un texto o una imagen y aparecerá aquí."
    }
    ColumnLayout {
        id: listCol
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            id: rep
            model: cb.results
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property bool sel: index === cb.cur
                Layout.fillWidth: true
                Layout.preferredHeight: modelData.image !== "" ? 64 : Math.max(40, txt.implicitHeight + 20)
                radius: 10
                color: sel ? Theme.glassHi : ma.containsMouse ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(1, 1, 1, 0.03)
                border.width: 1; border.color: sel ? Theme.strokeHi : "transparent"
                Behavior on color { ColorAnimation { duration: 150 } }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cb.pick(row.index) }
                RowLayout {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 8 }
                    spacing: 12
                    Image {
                        visible: row.modelData.image !== ""
                        Layout.preferredWidth: 84; Layout.preferredHeight: 50
                        source: visible ? "file://" + row.modelData.image : ""
                        sourceSize.height: 100; fillMode: Image.PreserveAspectFit; asynchronous: true
                    }
                    Txt { id: txt; Layout.fillWidth: true; text: row.modelData.text; textFormat: Text.PlainText; font.pixelSize: cb.m.fs; wrapMode: Text.WrapAnywhere; maximumLineCount: 2 }
                    IconButton { icon: "close"; size: 28; opacity: ma.containsMouse || row.sel || activeFocus ? 1 : 0.35; onClicked: Clip.remove(row.modelData.id) }
                }
            }
        }
    }
}
