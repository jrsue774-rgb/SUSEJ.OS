import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Hora y fecha de la barra (fecha oculta en compacto).
Column {
    id: c
    required property var m
    SystemClock { id: clk; precision: SystemClock.Minutes }
    readonly property var loc: Qt.locale(Settings.clockLocale)
    readonly property bool cjk: Settings.clockLang === "ja" || Settings.clockLang === "zh"
    spacing: -2
    Txt {
        anchors.right: parent.right
        text: Qt.formatTime(clk.date, Config.use24h ? "HH:mm" : "h:mm AP")
        font.pixelSize: m.barFsLg
        font.weight: Font.DemiBold
    }
    Txt {
        visible: !m.compact
        anchors.right: parent.right
        text: {
            if (c.cjk) return Qt.formatDate(clk.date, "M月d日 ") + clk.date.toLocaleDateString(c.loc, "ddd");
            var s = clk.date.toLocaleDateString(c.loc, "ddd, d MMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        font.pixelSize: m.barFsSm
        color: Theme.textDim
    }
}
