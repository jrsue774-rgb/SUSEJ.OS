// SUSEJ OS — reloj del escritorio, en el centro del fondo de pantalla.
//
//        SÁBADO            ← el día, grande
//        ──────            ← línea de acento violeta
//   29 de noviembre de 2026
//       ( 22:15 )          ← la hora, en una cápsula de cristal
//
// Contraste: un halo oscuro muy suave detrás de todo (capas redondeadas con poca opacidad, sin
// shaders) + una sombra difusa en el texto (MultiEffect, de qt6-declarative). Se lee igual sobre
// un fondo claro que sobre uno oscuro. El contenido solo cambia una vez por minuto, así que la
// sombra apenas cuesta con el renderizado por software.
//
// Una superficie por monitor en la capa BOTTOM: encima del fondo y debajo de las ventanas. No
// acepta ratón ni teclado (máscara vacía): los clics pasan al escritorio. Se activa o desactiva
// con "desktopClock": true|false en appearance.json.
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

PanelWindow {
    id: win
    property date now: new Date()      // lo enlaza shell.qml al SystemClock compartido
    property real ui: 1.0              // escala de la interfaz (root.uiFor)
    property color accent: "#a855f7"
    property string fontFamily: "sans-serif"
    // SUSEJ: reloj estilo «día ancho, fino y espaciado». Montserrat (otf-montserrat, repo extra).
    property string clockFamily: "Montserrat"
    // El día no puede pasar del ~75 % del ancho: «MIÉRCOLES» con este espaciado mide ≈ 9,5 × tamaño.
    readonly property int dayPx: Math.round(Math.min(96 * win.ui, win.width * 0.078))
    property real insetTop: 0          // barra/dock: se centra en el espacio realmente visible
    property real insetBottom: 0

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "sea-shell:clock"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    readonly property var es: Qt.locale("es_ES")
    function cap(t) { return t.length ? t.charAt(0).toUpperCase() + t.slice(1) : t }
    // solo cambian al cambiar el minuto, aunque `now` avance cada segundo
    readonly property string dayText:  win.now.toLocaleDateString(win.es, "dddd").toUpperCase()
    readonly property string dateText: win.cap(win.now.toLocaleDateString(win.es, "d 'de' MMMM 'de' yyyy"))
    readonly property string timeText: Qt.formatTime(win.now, "HH:mm")

    Item {
        id: stage
        width: face.width; height: face.height
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: (win.insetTop - win.insetBottom) / 2

        // halo: tres óvalos concéntricos casi transparentes = degradado suave hacia el centro
        Repeater {
            model: 3
            Rectangle {
                required property int index
                anchors.centerIn: parent
                width: face.width + (140 - index * 50) * win.ui
                height: face.height + (110 - index * 40) * win.ui
                radius: height / 2
                color: Qt.rgba(0.03, 0.02, 0.06, 0.10 + index * 0.05)
            }
        }

        Column {
            id: face
            spacing: 10 * win.ui
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.55)
                shadowBlur: 0.6
                shadowVerticalOffset: 2
                blurMax: 24
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                // el espaciado también se añade tras la última letra: se compensa para que quede centrado
                anchors.horizontalCenterOffset: font.letterSpacing / 2
                text: win.dayText
                color: "#ffffff"
                font.family: win.clockFamily
                font.pixelSize: win.dayPx
                font.weight: Font.ExtraLight
                font.letterSpacing: Math.round(win.dayPx * 0.32)
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 72 * win.ui; height: Math.max(2, 3 * win.ui); radius: height / 2
                color: win.accent
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: font.letterSpacing / 2
                text: win.dateText.toUpperCase()
                color: Qt.rgba(1, 1, 1, 0.88)
                font.family: win.clockFamily
                font.pixelSize: Math.round(win.dayPx * 0.22)
                font.weight: Font.Light
                font.letterSpacing: Math.round(win.dayPx * 0.06)
            }
            Item { width: 1; height: 4 * win.ui }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: timeLabel.implicitWidth + 44 * win.ui
                height: timeLabel.implicitHeight + 14 * win.ui
                radius: height / 2
                color: Qt.rgba(1, 1, 1, 0.10)
                border.width: 1; border.color: Qt.rgba(win.accent.r, win.accent.g, win.accent.b, 0.65)
                Text {
                    id: timeLabel
                    anchors.centerIn: parent
                    text: win.timeText
                    color: "#ffffff"
                    font.family: win.clockFamily
                    font.pixelSize: Math.round(win.dayPx * 0.36)
                    font.weight: Font.Normal
                    font.letterSpacing: 2 * win.ui
                }
            }
        }
    }
}
