import QtQuick
import qs.theme

// Gráfica de línea con relleno degradado. `values` 0..1 (o normaliza con `max`).
Canvas {
    id: c
    property var values: []
    property real max: 1
    property color color: Theme.accent
    property int capacity: 40
    onValuesChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var v = c.values || [];
        if (v.length < 2) return;
        var n = c.capacity, step = width / (n - 1), off = n - v.length;
        var mx = c.max > 0 ? c.max : 1;
        function y(i) { return height - 2 - Math.max(0, Math.min(1, v[i] / mx)) * (height - 4); }
        ctx.beginPath();
        ctx.moveTo(off * step, y(0));
        for (var i = 1; i < v.length; i++) {
            var x0 = (off + i - 1) * step, x1 = (off + i) * step;
            ctx.bezierCurveTo((x0 + x1) / 2, y(i - 1), (x0 + x1) / 2, y(i), x1, y(i));
        }
        ctx.lineWidth = 2;
        ctx.strokeStyle = c.color;
        ctx.stroke();
        ctx.lineTo(width, height);
        ctx.lineTo(off * step, height);
        ctx.closePath();
        var g = ctx.createLinearGradient(0, 0, 0, height);
        g.addColorStop(0, Qt.rgba(c.color.r, c.color.g, c.color.b, 0.35));
        g.addColorStop(1, Qt.rgba(c.color.r, c.color.g, c.color.b, 0));
        ctx.fillStyle = g;
        ctx.fill();
    }
}
