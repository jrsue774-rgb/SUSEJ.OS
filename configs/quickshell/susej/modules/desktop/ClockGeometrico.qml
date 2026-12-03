import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.theme

// Reloj «Geométrico»: un solo color. El día, grande y muy espaciado, en Michroma; debajo la
// fecha y la hora entre guiones. Michroma solo tiene un peso fino: las letras del día se dibujan
// como trazados con un contorno proporcional (peso entre Medium y SemiBold) y llevan cortes
// angulares de plantilla. Estático: solo cambia con el minuto.
Item {
    id: gk
    property real sz: 160
    property string time: ""
    property string day: ""
    property string date: ""
    property bool cjk: false                   // Michroma no tiene japonés ni chino: fuente de respaldo
    property color tone: Theme.text

    FontLoader { id: mic; source: Qt.resolvedUrl("../../assets/fonts/Michroma-Regular.ttf") }
    readonly property int px: Math.round(sz * 0.42)
    readonly property real gap: px * 0.30       // espaciado entre letras
    readonly property real bold: px * 0.042     // grosor añadido
    FontMetrics { id: fm; font.family: mic.name; font.pixelSize: gk.px }

    implicitWidth: 2 * Math.ceil(Math.max(dayRow.width, dayCjk.width, dateTxt.width, timeTxt.width) / 2)     // par y entero: sin remuestreo
    implicitHeight: Math.ceil(timeTxt.y + timeTxt.height)
    opacity: 0.88
    layer.enabled: true
    layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "black"; shadowOpacity: 0.4; shadowBlur: 0.5; shadowVerticalOffset: gk.sz * 0.01 }

    // cortes por letra: [x, y] en fracción del ancho de la letra y de la altura de mayúscula
    readonly property var cuts: ({
        A: [[0.70, 0.40]], "Á": [[0.70, 0.40]], B: [[0.16, 0.30]], C: [[0.36, 0.02]], D: [[0.40, 0.98]], E: [[0.16, 0.74]], "É": [[0.16, 0.74]],
        G: [[0.36, 0.02]], J: [[0.86, 0.42]], M: [[0.30, 0.42]], N: [[0.50, 0.50]], O: [[0.66, 0.02], [0.34, 0.98]], R: [[0.42, 0.60]],
        S: [[0.50, 0.50]], T: [[0.50, 0.40]], U: [[0.40, 0.98]], V: [[0.32, 0.46]], W: [[0.66, 0.50]]
    })

    readonly property var marks: {
        var _ = fm.height, out = [], x = 0;
        if (!cjk) day.split("").forEach(function (c) {
            var a = fm.advanceWidth(c);
            (cuts[c] || []).forEach(function (k) { out.push({ x: x + k[0] * a, y: k[1] }); });
            x += a + gap;
        });
        return out;
    }

    // ------------------------------------------------ día
    Row {
        id: dayRow
        visible: !gk.cjk
        width: visible ? implicitWidth - gk.gap : 0
        anchors.horizontalCenter: parent.horizontalCenter
        layer.enabled: visible
        layer.smooth: true
        layer.effect: MultiEffect { maskEnabled: true; maskInverted: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0 }
        Repeater {
            id: letters
            model: gk.cjk ? [] : gk.day.split("")
            Item {
                id: lt
                required property string modelData
                readonly property real adv: { var _ = gk.px + mic.name; return fm.advanceWidth(modelData); }
                readonly property rect box: { var _ = gk.px + mic.name; return fm.tightBoundingRect(modelData); }
                width: adv + gk.gap; height: fm.height
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: gk.tone; strokeColor: gk.tone; strokeWidth: gk.bold; joinStyle: ShapePath.MiterJoin
                        // PathText coloca el borde del dibujo, no la línea base: se compensa con su caja real
                        PathText { x: lt.box.x; y: fm.ascent + lt.box.y; text: lt.modelData; font.family: mic.name; font.pixelSize: gk.px }
                    }
                }
            }
        }
    }
    Item {
        id: mask
        visible: false
        layer.enabled: true
        width: dayRow.width; height: dayRow.height
        readonly property real cap: { var _ = gk.px + mic.name + fm.height; return fm.tightBoundingRect("H").height; }
        readonly property real capTop: fm.ascent - cap
        Repeater {
            model: gk.marks
            Rectangle {
                required property var modelData
                width: Math.max(1.5, gk.px * 0.055); height: gk.px * 0.34
                x: modelData.x - width / 2; y: mask.capTop + modelData.y * mask.cap - height / 2
                rotation: 38; antialiasing: true
            }
        }
    }
    Text {
        id: dayCjk
        visible: gk.cjk
        width: visible ? implicitWidth : 0
        anchors.horizontalCenter: parent.horizontalCenter
        text: gk.day; color: gk.tone
        font.family: Theme.font; font.weight: Font.Medium; font.pixelSize: gk.px * 1.1; font.letterSpacing: gk.px * 0.5
    }

    // ------------------------------------------------ fecha y hora
    component Line: Text {
        x: Math.round((gk.implicitWidth - width + font.letterSpacing) / 2)
        color: gk.tone
        font.family: gk.cjk ? Theme.font : mic.name
        style: Text.Outline; styleColor: Theme.a(gk.tone, 0.22)       // un poco más de cuerpo en tamaño pequeño
    }
    Line { id: dateTxt; y: Math.round(fm.height + gk.sz * 0.02); text: gk.date; font.pixelSize: Math.max(12, Math.round(gk.sz * 0.115)); font.letterSpacing: font.pixelSize * 0.5 }
    Line { id: timeTxt; y: Math.round(dateTxt.y + dateTxt.height + gk.sz * 0.04); text: "– " + gk.time + " –"; font.pixelSize: Math.max(14, Math.round(gk.sz * 0.15)); font.letterSpacing: font.pixelSize * 0.34 }
}
