import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Menú contextual de una app del dock (clic derecho): nueva ventana / cerrar.
Glass {
    id: am
    required property var m
    required property var item
    signal done()

    readonly property int nWin: Apps.windowsOfItem(item).length
    readonly property var entries: {
        var e = [];
        if (item && item.entry) e.push({ id: "new", label: "Nueva ventana", glyph: "plus" });
        if (nWin > 0) e.push({ id: "close", label: nWin > 1 ? "Cerrar (" + nWin + " ventanas)" : "Cerrar", glyph: "close" });
        return e;
    }

    radius: m.barRadius
    implicitWidth: col.implicitWidth + 2 * 6
    implicitHeight: col.implicitHeight + 2 * 6

    ColumnLayout {
        id: col
        anchors.centerIn: parent
        spacing: 2
        Txt {
            Layout.leftMargin: 10; Layout.rightMargin: 10; Layout.topMargin: 2; Layout.bottomMargin: 2
            Layout.maximumWidth: 220
            text: am.item ? am.item.label : ""
            font.pixelSize: m.barFsSm; font.weight: Font.DemiBold
            color: Theme.textDim
        }
        Repeater {
            model: am.entries
            delegate: Rectangle {
                required property var modelData
                Layout.preferredWidth: Math.max(140, row.implicitWidth + 24)
                Layout.preferredHeight: Math.max(26, m.barFs + 16)
                radius: 7
                color: ma.containsMouse ? (modelData.id === "close" ? Qt.rgba(1, 0.18, 0.33, 0.25) : Theme.glassHi) : "transparent"
                RowLayout {
                    id: row
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Ico { name: modelData.glyph; font.pixelSize: m.barIcon; color: modelData.id === "close" ? Theme.danger : Theme.textDim }
                    Txt { text: modelData.label; font.pixelSize: m.barFs }
                }
                Clickable {
                    id: ma; anchors.fill: parent
                    onClicked: {
                        if (modelData.id === "close") Apps.closeItem(am.item);
                        else Apps.newWindow(am.item);
                        am.done();
                    }
                }
            }
        }
    }
}
