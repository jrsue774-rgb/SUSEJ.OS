import QtQuick
import Quickshell
import qs.theme
import qs.widgets

// Reloj grande central: hora, día, fecha y lema. Se escala para caber en el
// área libre que le asigna el escritorio (nunca se superpone con paneles).
Item {
    id: bc
    required property var m

    SystemClock { id: clk; precision: SystemClock.Minutes }
    readonly property var loc: Qt.locale(Config.locale)
    readonly property int sz: m.clockSize

    // escala de ajuste al hueco disponible
    readonly property real fit: Math.min(1, width / Math.max(1, col.implicitWidth), height / Math.max(1, col.implicitHeight))

    Column {
        id: col
        anchors.centerIn: parent
        scale: bc.fit
        spacing: Math.round(bc.sz * 0.06)

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(bc.sz * 0.06)
            Text {
                id: time
                text: Config.use24h ? Qt.formatTime(clk.date, "HH:mm") : Qt.formatTime(clk.date, "h:mm AP").split(" ")[0]
                font.family: Theme.fontThin
                font.weight: Font.Thin
                font.pixelSize: bc.sz
                color: Theme.text
                style: Text.Raised
                styleColor: Qt.rgba(0.18, 0.48, 1, 0.35)
            }
            Text {
                visible: !Config.use24h
                anchors.baseline: time.baseline
                text: Qt.formatTime(clk.date, "AP")
                font.family: Theme.font
                font.pixelSize: Math.round(bc.sz * 0.2)
                color: Theme.accent
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clk.date.toLocaleDateString(bc.loc, "dddd").toUpperCase()
            font.pixelSize: Math.round(bc.sz * 0.2)
            font.letterSpacing: Math.round(bc.sz * 0.13)
            font.weight: Font.Light
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(bc.sz * 0.08)
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: bc.sz * 0.4; height: 1; color: Theme.textDim; opacity: 0.6 }
            Glass {
                width: dateTxt.implicitWidth + bc.sz * 0.2
                height: dateTxt.implicitHeight + bc.sz * 0.06
                radius: height / 2
                Txt {
                    id: dateTxt
                    anchors.centerIn: parent
                    text: clk.date.toLocaleDateString(bc.loc, "dd MMMM yyyy").toUpperCase()
                    font.pixelSize: Math.round(bc.sz * 0.12)
                    font.letterSpacing: 2
                }
            }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: bc.sz * 0.4; height: 1; color: Theme.textDim; opacity: 0.6 }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Config.motto
            font.pixelSize: Math.round(bc.sz * 0.11)
            color: Theme.textDim
        }
    }
}
