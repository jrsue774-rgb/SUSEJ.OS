import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Reloj grande central: hora, día, fecha y lema. Se escala para caber en el
// área libre que le asigna el escritorio (nunca se superpone con paneles).
Item {
    id: bc
    required property var m

    SystemClock { id: clk; precision: SystemClock.Minutes }
    readonly property var loc: Qt.locale(Settings.clockLocale)
    readonly property bool cjk: Settings.clockLang === "ja" || Settings.clockLang === "zh"
    readonly property bool bold: Settings.clockStyle === "negrita"
    readonly property string hm: Config.use24h ? Qt.formatTime(clk.date, "HH:mm") : Qt.formatTime(clk.date, "h:mm AP").split(" ")[0]
    readonly property int sz: m.clockSize

    // escala de ajuste al hueco disponible
    readonly property real fit: Math.min(1, width / Math.max(1, col.implicitWidth), height / Math.max(1, col.implicitHeight))

    // clic en el reloj → calendario
    MouseArea {
        anchors.centerIn: col
        width: col.width * bc.fit; height: col.height * bc.fit
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.toggle("calendar")
    }

    Column {
        id: col
        anchors.centerIn: parent
        scale: bc.fit
        spacing: Math.round(bc.sz * 0.06)

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(bc.sz * 0.06)
            // estilo «fino»: dígitos finos · «negrita»: horas gruesas y minutos en el color de acento
            Text {
                id: time
                textFormat: Text.StyledText
                text: bc.bold
                    ? bc.hm.split(":")[0] + "<font color='" + Theme.accent + "'>:" + bc.hm.split(":")[1] + "</font>"
                    : bc.hm
                font.family: bc.bold ? Theme.font : Theme.fontThin
                font.weight: bc.bold ? Font.Black : Font.Thin
                font.pixelSize: bc.bold ? Math.round(bc.sz * 0.9) : bc.sz
                font.features: ({ "tnum": 1 })
                color: Theme.text
                style: bc.bold ? Text.Normal : Text.Raised
                styleColor: Theme.accentSoft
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
            text: bc.cjk ? clk.date.toLocaleDateString(bc.loc, "dddd") : clk.date.toLocaleDateString(bc.loc, "dddd").toUpperCase()
            font.pixelSize: Math.round(bc.sz * 0.2)
            font.letterSpacing: bc.cjk ? Math.round(bc.sz * 0.04) : Math.round(bc.sz * 0.13)
            font.weight: bc.bold ? Font.DemiBold : Font.Light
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
                    text: bc.cjk ? Qt.formatDate(clk.date, "yyyy年M月d日")
                                 : clk.date.toLocaleDateString(bc.loc, "dd MMMM yyyy").toUpperCase()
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
