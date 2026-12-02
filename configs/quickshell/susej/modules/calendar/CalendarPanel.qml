import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Calendario mensual SUSEJ (clic en el reloj grande o en la hora de la barra).
// Semana de lunes a domingo, hoy resaltado, días de otros meses atenuados.
// Cambiar de mes: botones ‹ ›, rueda del ratón o flechas ←/→; «Hoy» vuelve al mes actual.
// Nombres de mes y día en el idioma elegido para el reloj (Settings.clockLang).
Glass {
    id: cal
    required property var m
    signal closeRequested()

    SystemClock { id: clk; precision: SystemClock.Minutes }
    readonly property date today: clk.date
    property int year: today.getFullYear()
    property int month: today.getMonth()          // 0..11
    readonly property var loc: Qt.locale(Settings.clockLocale)
    readonly property bool cjk: Settings.clockLang === "ja" || Settings.clockLang === "zh"

    function shift(d) {
        var mo = month + d, y = year;
        while (mo < 0) { mo += 12; y--; }
        while (mo > 11) { mo -= 12; y++; }
        month = mo; year = y;
    }
    function goToday() { year = today.getFullYear(); month = today.getMonth(); }
    readonly property bool isCurrent: year === today.getFullYear() && month === today.getMonth()

    // 42 celdas (6 semanas) empezando en lunes
    readonly property var cells: {
        var first = new Date(year, month, 1);
        var offset = (first.getDay() + 6) % 7;               // lunes = 0
        var out = [];
        for (var i = 0; i < 42; i++) {
            var d = new Date(year, month, 1 - offset + i);
            out.push({ day: d.getDate(), inMonth: d.getMonth() === month,
                       today: d.toDateString() === today.toDateString(),
                       weekend: d.getDay() === 0 || d.getDay() === 6 });
        }
        return out;
    }
    readonly property string title: {
        if (cjk) return year + "年" + (month + 1) + "月";
        var n = loc.standaloneMonthName(month, Locale.LongFormat);
        return n.charAt(0).toUpperCase() + n.slice(1) + " " + year;
    }

    readonly property int pad: m.c(12, 14, 16)
    readonly property int cell: m.compact ? 34 : m.c(0, 38, 42)
    width: 7 * cell + 2 * pad
    implicitHeight: col.implicitHeight + 2 * pad
    radius: m.radius
    glow: true
    color: Theme.panel

    focus: true
    Keys.onLeftPressed: cal.shift(-1)
    Keys.onRightPressed: cal.shift(1)
    Keys.onEscapePressed: cal.closeRequested()

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: function (e) { cal.shift(e.angleDelta.y > 0 ? -1 : 1); }
    }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: cal.pad }
        spacing: m.c(8, 10, 10)

        // cabecera: mes y año, botones
        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Txt {
                Layout.fillWidth: true
                text: cal.title
                font.pixelSize: m.barFs + 4
                font.weight: Font.DemiBold
            }
            Rectangle {
                visible: !cal.isCurrent
                Layout.preferredHeight: 26; Layout.preferredWidth: todayTxt.implicitWidth + 16
                radius: 13
                color: todayMa.containsMouse ? Theme.glassHi : "transparent"
                border.width: 1; border.color: Theme.stroke
                Txt { id: todayTxt; anchors.centerIn: parent; text: cal.cjk ? "今日" : (Settings.clockLang === "en" ? "Today" : "Hoy"); font.pixelSize: m.barFsSm }
                Clickable { id: todayMa; anchors.fill: parent; onClicked: cal.goToday() }
            }
            Repeater {
                model: [{ g: "chevLeft", d: -1 }, { g: "chevRight", d: 1 }]
                delegate: Rectangle {
                    required property var modelData
                    Layout.preferredWidth: 28; Layout.preferredHeight: 28
                    radius: 14
                    color: navMa.containsMouse ? Theme.glassHi : "transparent"
                    Ico { anchors.centerIn: parent; name: modelData.g; font.pixelSize: m.barIcon - 2; color: Theme.textDim }
                    Clickable { id: navMa; anchors.fill: parent; onClicked: cal.shift(modelData.d) }
                }
            }
        }

        // días de la semana (lunes primero)
        Row {
            Repeater {
                model: 7
                delegate: Txt {
                    required property int index
                    width: cal.cell
                    horizontalAlignment: Text.AlignHCenter
                    // Locale.dayName: 0 = domingo; aquí 0 = lunes
                    text: {
                        var n = cal.loc.dayName((index + 1) % 7, Locale.ShortFormat);
                        return cal.cjk ? n : n.charAt(0).toUpperCase() + n.slice(1, 3);
                    }
                    font.pixelSize: m.barFsSm
                    font.weight: Font.DemiBold
                    color: index >= 5 ? Theme.accent : Theme.textMute
                }
            }
        }

        // cuadrícula del mes
        Grid {
            columns: 7
            Repeater {
                model: cal.cells
                delegate: Item {
                    required property var modelData
                    width: cal.cell; height: cal.cell * 0.86
                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) - 4; height: width
                        radius: width / 2
                        color: modelData.today ? Theme.accent : (dayMa.containsMouse && modelData.inMonth ? Theme.glassHi : "transparent")
                        // halo del día de hoy
                        Rectangle {
                            visible: modelData.today
                            z: -1; anchors.centerIn: parent
                            width: parent.width + 8; height: width; radius: width / 2
                            color: Theme.accentSoft
                        }
                    }
                    Txt {
                        anchors.centerIn: parent
                        text: modelData.day
                        font.pixelSize: m.barFs
                        font.weight: modelData.today ? Font.Bold : Font.Medium
                        color: modelData.today ? "white"
                             : !modelData.inMonth ? Theme.textMute
                             : modelData.weekend ? Theme.textDim : Theme.text
                        opacity: modelData.inMonth ? 1 : 0.45
                    }
                    MouseArea { id: dayMa; anchors.fill: parent; hoverEnabled: true }
                }
            }
        }

        // fecha de hoy completa (y volver con clic)
        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: cal.cjk ? Qt.formatDate(cal.today, "yyyy年M月d日 ") + cal.today.toLocaleDateString(cal.loc, "dddd")
                          : (function () {
                                var f = Settings.clockLang === "en" ? "dddd, MMMM d, yyyy" : "dddd, d 'de' MMMM 'de' yyyy";
                                var s = cal.today.toLocaleDateString(cal.loc, f);
                                return s.charAt(0).toUpperCase() + s.slice(1);
                            })()
            font.pixelSize: m.barFsSm
            color: Theme.textDim
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cal.goToday() }
        }
    }
}
