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
    readonly property bool bold: shown === "negrita"
    readonly property string hm: Config.use24h ? Qt.formatTime(clk.date, "HH:mm") : Qt.formatTime(clk.date, "h:mm AP").split(" ")[0]
    readonly property int sz: m.clockSize

    readonly property string ap: Config.use24h ? "" : Qt.formatTime(clk.date, "AP")
    readonly property string dayText: { var d = clk.date.toLocaleDateString(loc, "dddd"); return cjk ? d : d.toUpperCase(); }
    readonly property string dateText: cjk ? Qt.formatDate(clk.date, "yyyy年M月d日") : clk.date.toLocaleDateString(loc, "dd MMMM yyyy")

    // cambio de estilo: se desvanece, cambia y vuelve (solo entonces hay animación)
    property string shown: Settings.clockStyle
    Connections { target: Settings; function onClockStyleChanged() { swap.restart(); } }
    Component.onCompleted: shown = Settings.clockStyle      // rompe el enlace: desde aquí lo cambia `swap`
    SequentialAnimation {
        id: swap
        NumberAnimation { target: body; property: "opacity"; to: 0; duration: 150; easing.type: Easing.InCubic }
        ScriptAction { script: bc.shown = Settings.clockStyle }
        NumberAnimation { target: body; property: "opacity"; to: 1; duration: 220; easing.type: Easing.OutCubic }
    }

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

        // cuerpo del reloj según el estilo (Controles rápidos › Apariencia)
        Loader {
            id: body
            anchors.horizontalCenter: parent.horizontalCenter
            sourceComponent: bc.shown === "cyber" ? cyber : bc.shown === "pincel" ? pincel : classic
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Config.motto
            font.pixelSize: Math.round(bc.sz * 0.11)
            color: Theme.textDim
        }
        // clima (clic → panel)
        Glass {
            anchors.horizontalCenter: parent.horizontalCenter
            width: wr.implicitWidth + bc.sz * 0.22; height: wr.implicitHeight + bc.sz * 0.1
            radius: height / 2
            hovered: wMa.containsMouse
            Row {
                id: wr
                anchors.centerIn: parent
                spacing: Math.round(bc.sz * 0.06)
                Ico { anchors.verticalCenter: parent.verticalCenter; name: Weather.now ? Weather.icon(Weather.now.code, Weather.now.day) : Weather.offline ? "netOff" : "partly"; font.pixelSize: Math.max(13, Math.round(bc.sz * 0.14)); color: Theme.accent }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Settings.place.name + "  ·  " + (Weather.now ? Math.round(Weather.now.temp) + " °C" : Weather.offline ? (Weather.httpError ? "No disponible" : "Sin conexión") : "…")
                    font.pixelSize: Math.max(11, Math.round(bc.sz * 0.1))
                }
            }
            MouseArea { id: wMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggle("weather") }
        }
    }

    Component { id: cyber;  ClockCyber  { sz: bc.sz * 1.0; hm: bc.hm; ap: bc.ap; day: bc.dayText; date: bc.dateText.toUpperCase(); cjk: bc.cjk } }
    Component { id: pincel; ClockPincel { sz: bc.sz * 1.02; hm: bc.hm; ap: bc.ap; day: bc.dayText; date: bc.dateText; cjk: bc.cjk } }
    Component {
        id: classic
        Column {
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
        }
    }
}
