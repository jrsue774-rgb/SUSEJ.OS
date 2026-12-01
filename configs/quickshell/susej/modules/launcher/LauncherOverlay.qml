import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Lanzador de apps SUSEJ: cubre la pantalla (fondo oscurecido: clic fuera = cerrar)
// y muestra un panel centrado bajo la barra con buscador y cuadrícula de apps.
// Teclado: escribir = buscar · flechas/Tab = moverse · Enter = abrir · Esc = cerrar.
Item {
    id: lo
    required property var m
    property int topReserve: m.barH + m.margin        // espacio de la barra
    property int bottomReserve: m.dockH + m.margin    // espacio del dock
    signal closeRequested()

    property string query: ""
    // Qt simula un movimiento del ratón al aparecer el panel bajo un cursor quieto:
    // el ratón solo cambia la selección pasados 300 ms desde que se abre.
    property bool hoverArmed: false
    Timer { interval: 300; running: true; onTriggered: lo.hoverArmed = true }
    readonly property var results: Launcher.search(query)

    // teclado (devuelve true si la tecla se usó). Separado para poder probarlo en la vista previa.
    function handleKey(k, mods) {
        if (k === Qt.Key_Escape) { lo.closeRequested(); return true; }
        if (k === Qt.Key_Return || k === Qt.Key_Enter) { lo.launchCurrent(); return true; }
        if (k === Qt.Key_Down) { grid.moveCurrentIndexDown(); return true; }
        if (k === Qt.Key_Up) { grid.moveCurrentIndexUp(); return true; }
        if (k === Qt.Key_Right || (k === Qt.Key_Tab && !(mods & Qt.ShiftModifier))) { grid.moveCurrentIndexRight(); return true; }
        if (k === Qt.Key_Left || k === Qt.Key_Backtab) { grid.moveCurrentIndexLeft(); return true; }
        if (k === Qt.Key_PageDown) { grid.currentIndex = Math.min(lo.results.length - 1, grid.currentIndex + grid.cols * 3); return true; }
        if (k === Qt.Key_PageUp) { grid.currentIndex = Math.max(0, grid.currentIndex - grid.cols * 3); return true; }
        return false;
    }

    function launchCurrent() {
        if (grid.currentIndex >= 0 && grid.currentIndex < results.length) {
            Launcher.launch(results[grid.currentIndex]);
            lo.closeRequested();
        }
    }

    // fondo: oscurece y cierra al hacer clic fuera del panel
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.0, 0.01, 0.05, 0.45)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: lo.closeRequested() }
    }

    Glass {
        id: panel
        readonly property int pad: m.c(12, 14, 18)
        readonly property int availH: lo.height - lo.topReserve - lo.bottomReserve - 2 * m.gap
        width: Math.min(lo.width - 2 * m.margin, m.compact ? 560 : m.c(0, 620, 700))
        height: Math.min(availH, search.height + gridBox.idealH + footer.height + 2 * pad + 2 * m.gap)
        anchors.horizontalCenter: parent.horizontalCenter
        y: lo.topReserve + m.gap
        radius: m.radius
        glow: true
        color: Qt.rgba(0.03, 0.05, 0.16, 0.96)

        // el panel absorbe sus clics (no llegan al fondo)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        // ------------------------------------------------ buscador
        Rectangle {
            id: search
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: panel.pad }
            height: m.c(36, 40, 44)
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.06)
            border.width: 1
            border.color: input.activeFocus ? Theme.strokeHi : Theme.stroke

            RowLayout {
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                spacing: 10
                Ico { name: "search"; font.pixelSize: m.barIcon + 1; color: Theme.accent }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    TextInput {
                        id: input
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                        focus: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: m.barFs + 2
                        clip: true
                        onTextChanged: { lo.query = text; grid.currentIndex = 0; grid.positionViewAtBeginning(); }
                        Component.onCompleted: {
                            forceActiveFocus();
                            // vista previa: texto y pasos de prueba para capturas
                            if (Config.isPreview) {
                                text = Quickshell.env("SUSEJ_DEMO_QUERY") || "";
                                var n = parseInt(Quickshell.env("SUSEJ_DEMO_MOVE") || "0");
                                for (var i = 0; i < n; i++) grid.moveCurrentIndexRight();
                                // SUSEJ_DEMO_KEYS=Down,Right,Return… → pulsa esas teclas (registra cada paso)
                                var ks = (Quickshell.env("SUSEJ_DEMO_KEYS") || "").split(",").filter(function (x) { return x !== ""; });
                                for (var j = 0; j < ks.length; j++) {
                                    lo.handleKey(Qt["Key_" + ks[j]], 0);
                                    console.log("SUSEJ prueba tecla", ks[j], "→ índice", grid.currentIndex,
                                                grid.currentIndex >= 0 && lo.results[grid.currentIndex] ? lo.results[grid.currentIndex].name : "", "| panel:", ShellState.panel);
                                }
                            }
                        }

                        Keys.onPressed: function (ev) { ev.accepted = lo.handleKey(ev.key, ev.modifiers); }
                    }
                    Txt {   // texto de ayuda
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        visible: input.text === ""
                        text: "Buscar aplicaciones…"
                        font.pixelSize: m.barFs + 2
                        color: Theme.textMute
                    }
                }
                Txt {
                    text: lo.results.length + (lo.results.length === 1 ? " app" : " apps")
                    font.pixelSize: m.barFsSm
                    color: Theme.textMute
                }
            }
        }

        // ------------------------------------------------ cuadrícula
        Item {
            id: gridBox
            anchors { left: parent.left; right: parent.right; top: search.bottom; bottom: footer.top
                      leftMargin: panel.pad; rightMargin: panel.pad; topMargin: m.gap; bottomMargin: m.gap }
            // alto ideal: hasta 4 filas a la vista, el resto con scroll
            readonly property int idealH: Math.max(grid.cellHeight, Math.min(4, Math.ceil(lo.results.length / grid.cols)) * grid.cellHeight)

            GridView {
                id: grid
                anchors.fill: parent
                readonly property int cols: Math.max(3, Math.floor(width / (m.compact ? 104 : m.c(0, 108, 116))))
                cellWidth: Math.floor(width / cols)
                cellHeight: m.compact ? 80 : m.c(0, 94, 104)
                clip: true
                model: lo.results
                currentIndex: 0
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationWraps: false
                highlightMoveDuration: Theme.anim ? 80 : 0
                highlight: Rectangle {
                    radius: m.barRadius
                    color: Theme.glassHi
                    border.width: 1
                    border.color: Theme.strokeHi
                }

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    width: grid.cellWidth
                    height: grid.cellHeight

                    ColumnLayout {
                        anchors { fill: parent; margins: 6 }
                        spacing: 4
                        Image {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: m.compact ? 32 : m.c(0, 40, 46); Layout.preferredHeight: Layout.preferredWidth
                            source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable")
                            sourceSize: Qt.size(96, 96)
                            asynchronous: true
                            smooth: true
                        }
                        Txt {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: cell.modelData.name
                            font.pixelSize: m.barFsSm + 1
                            color: cell.index === grid.currentIndex ? Theme.text : Theme.textDim
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignTop
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: if (lo.hoverArmed && grid.currentIndex !== cell.index) grid.currentIndex = cell.index
                        onClicked: { grid.currentIndex = cell.index; lo.launchCurrent(); }
                    }
                }
            }

            // barra de desplazamiento fina
            Rectangle {
                visible: grid.contentHeight > grid.height
                anchors.right: parent.right
                anchors.rightMargin: -panel.pad / 2 - 1
                width: 3; radius: 1.5
                color: Theme.strokeHi
                y: grid.visibleArea.yPosition * grid.height
                height: Math.max(20, grid.visibleArea.heightRatio * grid.height)
            }

            Column {
                anchors.centerIn: parent
                visible: lo.results.length === 0
                spacing: 4
                Ico { anchors.horizontalCenter: parent.horizontalCenter; name: "search"; font.pixelSize: 26; color: Theme.textMute }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Sin resultados para «" + lo.query + "»"; font.pixelSize: m.barFs; color: Theme.textMute }
            }
        }

        // ------------------------------------------------ pie
        Txt {
            id: footer
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: panel.pad }
            text: m.compact ? "Enter abrir · Esc cerrar" : "Flechas para moverse · Enter para abrir · Esc para cerrar"
            font.pixelSize: m.barFsSm
            color: Theme.textMute
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
