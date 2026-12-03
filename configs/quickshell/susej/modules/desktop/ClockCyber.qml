import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.theme

// Reloj «Cyber»: Orbitron Black con cortes de plantilla, anillo HUD parcial y marcos de
// esquinas cortadas. Todo se dibuja una vez (sin animaciones); colores de Theme.accent/accent2.
Item {
    id: ck
    property real sz: 160
    property string hm: ""
    property string ap: ""
    property string day: ""
    property string date: ""
    property bool cjk: false

    FontLoader { id: orb; source: Qt.resolvedUrl("../../assets/fonts/Orbitron.ttf") }
    readonly property string fam: orb.name
    readonly property real ringD: sz * 1.5
    readonly property real overlap: ringD * 0.36          // dónde empieza la hora sobre el anillo
    implicitWidth: overlap + digits.width + apTxt.width + sz * 0.1
    implicitHeight: dateBox.y + dateBox.height

    // rectángulo de esquinas cortadas (arriba-izquierda y abajo-derecha)
    component CutBox: Shape {
        id: cb
        property real cut: 10
        property color fill: Theme.a(Theme.bg, 0.78)
        property color line: Theme.accent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: cb.line; strokeWidth: 1.5; fillColor: cb.fill; joinStyle: ShapePath.MiterJoin
            startX: cb.cut; startY: 1
            PathLine { x: cb.width - 1; y: 1 }
            PathLine { x: cb.width - 1; y: cb.height - cb.cut }
            PathLine { x: cb.width - cb.cut; y: cb.height - 1 }
            PathLine { x: 1; y: cb.height - 1 }
            PathLine { x: 1; y: cb.cut }
            PathLine { x: cb.cut; y: 1 }
        }
    }
    component Arc: ShapePath {
        id: ar
        property real r: 10
        property real from: 0
        property real sweep: 90
        fillColor: "transparent"; capStyle: ShapePath.FlatCap
        PathAngleArc { centerX: ck.ringD / 2; centerY: ck.ringD / 2; radiusX: ar.r; radiusY: ar.r; startAngle: ar.from; sweepAngle: ar.sweep }
    }

    // ------------------------------------------------ anillo HUD
    Shape {
        width: ck.ringD; height: ck.ringD
        preferredRendererType: Shape.CurveRenderer
        Arc { r: ck.ringD * 0.46; from: 188; sweep: 118; strokeColor: Theme.accent2; strokeWidth: ck.sz * 0.055 }   // rojo, arriba
        Arc { r: ck.ringD * 0.46; from: 62; sweep: 108; strokeColor: Theme.accent; strokeWidth: ck.sz * 0.055 }     // azul, abajo
        Arc { r: ck.ringD * 0.375; from: 0; sweep: 360; strokeColor: Theme.a(Theme.text, 0.35); strokeWidth: 1.3 }  // círculo fino
        Arc { r: ck.ringD * 0.415; from: 150; sweep: 60; strokeColor: Theme.a(Theme.accent, 0.8); strokeWidth: 2; strokeStyle: ShapePath.DashLine; dashPattern: [2, 3] }
    }

    // ------------------------------------------------ hora con cortes de plantilla
    Row {
        id: digits
        x: ck.overlap
        y: ck.ringD / 2 - height / 2
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskInverted: true; maskSource: cuts; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0
            shadowEnabled: true; shadowColor: "black"; shadowOpacity: 0.55; shadowBlur: 0.7; shadowVerticalOffset: ck.sz * 0.02 }
        Repeater {
            id: chars
            model: ck.hm.split("")
            Text {
                required property string modelData
                text: modelData
                font.family: ck.fam; font.weight: Font.Black; font.variableAxes: ({ "wght": 900 })
                font.pixelSize: Math.round(ck.sz * 0.94)
                color: "white"
                // cifras de ancho fijo: la hora no se mueve al cambiar de minuto
                width: modelData === ":" ? ck.sz * 0.36 : ck.sz * 0.84
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
    Item {
        id: cuts
        visible: false
        layer.enabled: true
        width: digits.width; height: digits.height
        Repeater {
            model: ck.hm.length
            Item {
                id: cut
                required property int index
                readonly property bool colon: ck.hm[index] === ":"
                readonly property Item ch: { var _ = ck.hm; return chars.count > index ? chars.itemAt(index) : null; }
                x: ch ? ch.x : 0; width: ch ? ch.width : 0; height: cuts.height
                visible: !colon
                Rectangle {   // corte oblicuo arriba a la derecha
                    x: cut.width * 0.64; y: cut.height * 0.1; width: Math.max(2, ck.sz * 0.028); height: cut.height * 0.34
                    rotation: 24; antialiasing: true
                }
                Rectangle {   // y abajo a la izquierda
                    x: cut.width * 0.33; y: cut.height * 0.56; width: Math.max(2, ck.sz * 0.028); height: cut.height * 0.34
                    rotation: 24; antialiasing: true
                }
            }
        }
        Rectangle { y: cuts.height * 0.575; width: cuts.width; height: Math.max(1, ck.sz * 0.013) }   // línea fina de lado a lado
    }
    Text {
        id: apTxt
        visible: text !== ""
        width: visible ? implicitWidth : 0
        x: digits.x + digits.width + ck.sz * 0.06
        y: digits.y + digits.height * 0.5 + ck.sz * 0.34 - height * 0.8
        text: ck.ap
        font.family: ck.fam; font.weight: Font.Bold; font.variableAxes: ({ "wght": 700 })
        font.pixelSize: Math.round(ck.sz * 0.2)
        color: Theme.accent
        style: Text.Outline; styleColor: Qt.rgba(0, 0, 0, 0.35)
    }

    // ------------------------------------------------ día y fecha
    CutBox {
        id: dayBox
        cut: ck.sz * 0.09
        width: dayTxt.implicitWidth + ck.sz * 0.36; height: ck.sz * 0.35
        x: (ck.implicitWidth - width) / 2
        y: ck.ringD / 2 + ck.sz * 0.46
        Text {
            id: dayTxt
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: font.letterSpacing / 2
            text: ck.day
            font.family: ck.cjk ? Theme.font : ck.fam; font.weight: Font.Bold; font.variableAxes: ck.cjk ? ({}) : ({ "wght": 700 })
            font.pixelSize: Math.round(ck.sz * 0.165)
            font.letterSpacing: ck.sz * (ck.cjk ? 0.1 : 0.13)
            color: "white"
        }
    }
    CutBox {
        id: dateBox
        cut: ck.sz * 0.06
        line: Theme.a(Theme.accent, 0.55)
        width: dateTxt.implicitWidth + ck.sz * 0.26; height: ck.sz * 0.235
        x: (ck.implicitWidth - width) / 2
        y: dayBox.y + dayBox.height + ck.sz * 0.09
        Text {
            id: dateTxt
            anchors.centerIn: parent
            text: ck.date
            font.family: ck.cjk ? Theme.font : ck.fam; font.weight: Font.DemiBold; font.variableAxes: ck.cjk ? ({}) : ({ "wght": 600 })
            font.pixelSize: Math.round(ck.sz * 0.105); font.letterSpacing: 1.5
            color: Theme.text
        }
    }
    Repeater {   // tres rayas rojas a la izquierda y tres azules a la derecha
        model: 6
        Rectangle {
            required property int index
            readonly property bool izq: index < 3
            width: ck.sz * 0.032; height: ck.sz * 0.16; rotation: 24; antialiasing: true
            color: izq ? Theme.accent2 : Theme.accent
            y: dateBox.y + (dateBox.height - height) / 2
            x: izq ? dateBox.x - ck.sz * 0.12 - index * ck.sz * 0.085 : dateBox.x + dateBox.width + ck.sz * 0.09 + (index - 3) * ck.sz * 0.085
        }
    }
}
