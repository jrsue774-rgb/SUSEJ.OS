import QtQuick
import QtQuick.Effects
import qs.theme

// Reloj «Pincel»: tinta japonesa. Kaushan Script con vetas de pincel seco, círculo ensō y
// trazos propios dibujados por código (semilla fija: siempre salen iguales). Se pintan una
// sola vez en blanco y toman el color del tema con un efecto, sin repintar.
Item {
    id: pk
    property real sz: 160
    property string hm: ""
    property string ap: ""
    property string day: ""
    property string date: ""
    property bool cjk: false

    FontLoader { id: kau; source: Qt.resolvedUrl("../../assets/fonts/KaushanScript-Regular.ttf") }
    readonly property real ringD: sz * 1.55
    readonly property real overlap: ringD * 0.34
    implicitWidth: overlap + time.implicitWidth + apTxt.width + sz * 0.08
    implicitHeight: dateTxt.y + dateTxt.height + sz * 0.04

    function rng(seed) { var s = seed; return function () { s = (s * 16807) % 2147483647; return s / 2147483647; }; }

    // trazo de cerdas: muchas líneas finas con huecos y finales desiguales
    component Brush: Canvas {
        property var draw
        layer.enabled: true
        property color tint: "white"
        layer.effect: MultiEffect { colorization: 1; colorizationColor: tint }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: { var c = getContext("2d"); c.reset(); c.strokeStyle = "white"; c.fillStyle = "white"; c.lineCap = "round"; if (width > 4 && draw) draw(c, width, height); }
    }

    // ------------------------------------------------ ensō
    Brush {
        width: pk.ringD; height: pk.ringD
        tint: Theme.accent2
        draw: function (c, w, h) {
            var r = pk.rng(4711), n = 46, R = w * 0.4, th = w * 0.095;
            for (var i = 0; i < n; i++) {
                var k = i / (n - 1) - 0.5, dry = r();
                var a0 = -0.42 + r() * 0.1 + Math.abs(k) * 0.16, a1 = a0 + 5.15 - r() * 0.5 - (dry > 0.72 ? r() * 1.4 : 0);
                c.globalAlpha = 0.55 + r() * 0.45;
                c.lineWidth = th / n * (1.2 + r() * 1.7);
                c.beginPath();
                var up = true, steps = 90;
                for (var j = 0; j <= steps; j++) {
                    var t = j / steps, a = a0 + (a1 - a0) * t;
                    // el trazo empieza cargado, se afina al final y tiembla un poco
                    var press = 0.75 + 0.5 * Math.sin(Math.PI * Math.min(1, t * 1.25 + 0.1));
                    var rad = R + k * th * press + Math.sin(a * 2 + 1) * w * 0.012;
                    var x = w / 2 + Math.cos(a) * rad, y = h / 2 + Math.sin(a) * rad * 0.97;
                    if (t > 0.55 && r() < 0.05 * dry * 2) { up = true; continue; }   // pincel seco
                    if (up) { c.moveTo(x, y); up = false; } else c.lineTo(x, y);
                }
                c.stroke();
            }
            c.globalAlpha = 0.8;                                                      // salpicaduras
            for (var q = 0; q < 14; q++) { var b = 4.4 + r() * 0.9, d = R * (1.0 + r() * 0.2); c.beginPath(); c.arc(w / 2 + Math.cos(b) * d, h / 2 + Math.sin(b) * d, w * (0.002 + r() * 0.006), 0, 7); c.fill(); }
        }
    }

    // ------------------------------------------------ hora
    Item {
        id: tilt
        x: pk.overlap; y: pk.ringD / 2 - height * 0.52
        width: time.implicitWidth + pk.sz * 0.1; height: time.implicitHeight
        rotation: -3.5
        Text {
            id: time
            text: pk.hm
            leftPadding: pk.sz * 0.05; rightPadding: pk.sz * 0.05
            font.family: kau.name; font.pixelSize: Math.round(pk.sz * 1.12)
            color: "white"
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true; maskInverted: true; maskSource: dry; maskThresholdMin: 0.4; maskSpreadAtMin: 0.6
                shadowEnabled: true; shadowColor: "black"; shadowOpacity: 0.45; shadowBlur: 0.5; shadowVerticalOffset: pk.sz * 0.02
            }
        }
        Canvas {   // vetas y mordiscos que dejan los bordes ásperos
            id: dry
            visible: false
            layer.enabled: true
            width: time.width; height: time.height
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"), r = pk.rng(97), w = width, h = height;
                c.reset(); c.strokeStyle = "white"; c.lineCap = "round";
                for (var i = 0; i < 150; i++) {
                    var x = r() * w, y = h * (0.12 + r() * 0.76), l = pk.sz * (0.03 + r() * 0.2), g = 0.5 + r() * 0.35;
                    c.globalAlpha = 0.6 + r() * 0.4; c.lineWidth = Math.max(0.7, pk.sz * (0.003 + r() * 0.008));
                    c.beginPath(); c.moveTo(x, y); c.lineTo(x + l * g * 0.6, y - l); c.stroke();
                }
            }
        }
    }
    Text {
        id: apTxt
        visible: text !== ""
        width: visible ? implicitWidth : 0
        x: pk.overlap + time.implicitWidth - pk.sz * 0.06
        y: pk.ringD / 2 + pk.sz * 0.02
        rotation: -3.5
        text: pk.ap
        font.family: kau.name; font.pixelSize: Math.round(pk.sz * 0.25)
        color: Theme.accent2
    }

    // ------------------------------------------------ día, solapando un poco la hora
    Text {
        id: dayTxt
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: pk.sz * 0.12
        y: pk.ringD / 2 + pk.sz * 0.27
        rotation: -3.5
        text: pk.day
        padding: pk.sz * 0.06
        font.family: pk.cjk ? Theme.font : kau.name; font.weight: pk.cjk ? Font.Black : Font.Normal
        font.pixelSize: Math.round(pk.sz * 0.4)
        font.letterSpacing: pk.sz * (pk.cjk ? 0.04 : 0.012)
        color: Theme.accent2
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "black"; shadowOpacity: 0.8; shadowBlur: 0.6; shadowVerticalOffset: pk.sz * 0.02 }
    }

    // ------------------------------------------------ fecha entre dos trazos
    Text {
        id: dateTxt
        anchors.horizontalCenter: parent.horizontalCenter
        y: dayTxt.y + dayTxt.height - pk.sz * 0.03
        text: pk.date
        font.family: pk.cjk ? Theme.font : kau.name; font.weight: pk.cjk ? Font.Medium : Font.Normal
        font.italic: pk.cjk
        font.pixelSize: Math.round(pk.sz * 0.17)
        color: "white"
        style: Text.Raised; styleColor: Qt.rgba(0, 0, 0, 0.5)
    }
    Repeater {
        model: 2
        Brush {
            required property int index
            width: pk.sz * 0.62; height: pk.sz * 0.07
            x: index === 0 ? dateTxt.x - width - pk.sz * 0.08 : dateTxt.x + dateTxt.width + pk.sz * 0.08
            y: dateTxt.y + (dateTxt.height - height) / 2
            rotation: index === 0 ? -1.5 : 178.5
            draw: function (c, w, h) {
                var r = pk.rng(31 + index * 7);
                for (var i = 0; i < 9; i++) {
                    var y = h * (0.3 + 0.4 * i / 8);
                    c.globalAlpha = 0.45 + r() * 0.5; c.lineWidth = Math.max(0.8, h * (0.05 + r() * 0.09));
                    c.beginPath(); c.moveTo(w * (0.02 + r() * 0.22), y); c.quadraticCurveTo(w * 0.5, y - h * 0.16, w * (0.86 + r() * 0.12), y + h * 0.05); c.stroke();
                }
            }
        }
    }
}
