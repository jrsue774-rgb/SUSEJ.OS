import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.widgets

// Vista general de ventanas (Super+Tab): cuadrícula con miniatura, icono y título.
// Super+Tab / Tab / flechas para elegir, Enter o clic para ir, Supr o ✕ para cerrar, Esc para salir.
Item {
    id: wo
    required property var m
    signal closeRequested()
    readonly property bool demo: Config.isPreview && Quickshell.env("SUSEJ_DEMO_WINDOWS") !== null
    readonly property var wins: demo ? demoWins : ToplevelManager.toplevels.values
    readonly property var demoWins: {           // solo en la vista previa, sin miniaturas reales
        var n = parseInt(Quickshell.env("SUSEJ_DEMO_WINDOWS") || "0"), a = [["kitty", "~ — zsh"], ["firefox", "Arch Linux — Mozilla Firefox"], ["thunar", "Descargas"], ["mpv", "vídeo.mp4"]], o = [];
        for (var i = 0; i < n; i++) o.push({ appId: a[i % 4][0], title: a[i % 4][1], activated: i === 0 });
        return o;
    }
    property int cur: 0
    readonly property int n: wins.length
    onNChanged: cur = Math.max(0, Math.min(cur, n - 1))
    Component.onCompleted: {
        var a = wins.findIndex(function (w) { return w.activated; });
        cur = n > 1 ? (a + 1) % n : 0;           // como Alt+Tab: la siguiente a la activa
    }
    function next(d) { if (n > 0) cur = (cur + (d || 1) + n) % n; }
    function go(i) { var w = wins[i]; if (w && w.activate) w.activate(); closeRequested(); }
    function shut(i) { if (wins[i] && wins[i].close) wins[i].close(); }
    function demoState() { return n + " ventanas, elegida " + cur; }
    Connections { target: ShellState; function onNextWindow() { wo.next(1); } }

    focus: true
    Keys.onPressed: function (e) {
        var k = e.key; e.accepted = true;
        if (k === Qt.Key_Escape) closeRequested();
        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) go(cur);
        else if (k === Qt.Key_Delete) shut(cur);
        else if (k === Qt.Key_Backtab || k === Qt.Key_Left) next(-1);
        else if (k === Qt.Key_Tab || k === Qt.Key_Right) next(1);
        else if (k === Qt.Key_Down) cur = Math.min(n - 1, cur + grid.cols);
        else if (k === Qt.Key_Up) cur = Math.max(0, cur - grid.cols);
        else e.accepted = false;
    }

    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: m.barH + 2 * m.margin + 8 }
        spacing: 2
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Ventanas abiertas"; font.pixelSize: m.fsLg + 2; font.weight: Font.DemiBold }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; visible: wo.n > 0; text: "Tab para elegir  ·  Enter para ir  ·  Supr para cerrar"; font.pixelSize: m.fsSm; color: Theme.textDim }
    }
    Column {
        anchors.centerIn: parent
        visible: wo.n === 0
        spacing: 8
        Ico { anchors.horizontalCenter: parent.horizontalCenter; name: "window"; font.pixelSize: 44; color: Theme.textMute }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "No hay ventanas abiertas"; font.pixelSize: m.fsLg; font.weight: Font.DemiBold }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Pulsa Super + D para abrir una aplicación"; font.pixelSize: m.fs; color: Theme.textDim }
    }

    Flickable {
        id: grid
        readonly property int cols: {
            var max = m.compact ? 3 : m.medium ? 4 : 5;
            return Math.max(1, Math.min(max, wo.n <= 3 ? wo.n : Math.ceil(Math.sqrt(wo.n * 1.4))));
        }
        readonly property int rows: Math.ceil(wo.n / cols)
        readonly property int gap: m.c(12, 18, 22)
        readonly property real cellW: Math.min((width - (cols - 1) * gap) / cols, m.compact ? 300 : 440)
        // 1-2 filas caben siempre enteras; con más, hay scroll
        readonly property real cellH: Math.min(cellW * 0.62 + 40, rows <= 2 ? (height - (rows - 1) * gap) / rows : 1e4)
        anchors { fill: parent; leftMargin: m.c(20, 50, 90); rightMargin: m.c(20, 50, 90); topMargin: m.barH + 80; bottomMargin: m.dockH + 3 * m.margin }
        contentHeight: Math.max(height, rows * cellH + (rows - 1) * gap)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        MouseArea { width: grid.width; height: grid.contentHeight; onClicked: wo.closeRequested() }
        Connections {
            target: wo
            function onCurChanged() {
                var y = Math.floor(wo.cur / grid.cols) * (grid.cellH + grid.gap);
                if (y < grid.contentY) grid.contentY = y;
                else if (y + grid.cellH > grid.contentY + grid.height) grid.contentY = y + grid.cellH - grid.height;
            }
        }

        Repeater {
            model: wo.wins
            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool sel: index === wo.cur
                readonly property var entry: DesktopEntries.heuristicLookup(modelData.appId || "")
                readonly property int row: Math.floor(index / grid.cols)
                readonly property int inRow: Math.min(grid.cols, wo.n - row * grid.cols)
                width: grid.cellW; height: grid.cellH
                x: (grid.width - inRow * width - (inRow - 1) * grid.gap) / 2 + (index % grid.cols) * (width + grid.gap)
                y: (grid.contentHeight - grid.rows * height - (grid.rows - 1) * grid.gap) / 2 + row * (height + grid.gap)
                radius: m.barRadius
                color: Theme.panel
                border.width: sel ? 2 : 1
                border.color: sel ? Theme.accent : Theme.stroke
                scale: sel ? 1.0 : 0.965
                Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on border.color { ColorAnimation { duration: 150 } }

                Rectangle {
                    id: shot
                    anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 8; bottomMargin: 40 }
                    radius: 8; color: Qt.rgba(0, 0, 0, 0.3)
                    Image {   // icono grande hasta que llega la miniatura (o si no es posible)
                        anchors.centerIn: parent
                        visible: !(thumb.item && thumb.item.hasContent)
                        width: Math.min(72, parent.height * 0.5); height: width
                        source: Quickshell.iconPath(card.entry ? card.entry.icon : card.modelData.appId || "", "application-x-executable")
                        sourceSize: Qt.size(128, 128)
                    }
                    Loader {
                        id: thumb
                        anchors.centerIn: parent
                        active: !wo.demo
                        sourceComponent: ScreencopyView {
                            captureSource: card.modelData
                            live: Theme.anim                         // en VM, una sola imagen fija
                            constraintSize: Qt.size(shot.width, shot.height)
                        }
                    }
                }
                Row {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 }
                    spacing: 8
                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20; height: 20; sourceSize: Qt.size(40, 40)
                        source: Quickshell.iconPath(card.entry ? card.entry.icon : card.modelData.appId || "", "application-x-executable")
                    }
                    Txt { anchors.verticalCenter: parent.verticalCenter; width: parent.width - 28; text: card.modelData.title || (card.entry ? card.entry.name : "Ventana"); textFormat: Text.PlainText; font.pixelSize: m.fsSm + 1; color: card.sel ? Theme.text : Theme.textDim }
                }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: wo.cur = card.index; onClicked: wo.go(card.index) }
                Rectangle {
                    anchors { right: parent.right; top: parent.top; margins: 12 }
                    width: 28; height: 28; radius: 14
                    visible: card.sel
                    color: xMa.containsMouse ? Theme.danger : Theme.panel
                    border.width: 1; border.color: Theme.stroke
                    Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: 15 }
                    MouseArea { id: xMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: wo.shut(card.index) }
                }
            }
        }
    }
}
