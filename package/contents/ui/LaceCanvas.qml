import QtQuick
import "lace.js" as Lace
Canvas {
    id: lace
    property var opts
    property string color
    property real under
    property var disp
    onOptsChanged: requestPaint()
    onColorChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset(); c.lineCap = "round"
        c.translate(2, 3); Lace.draw(c, width, height, opts, "rgba(0,0,0,0.35)")
        c.translate(-2, -3); Lace.draw(c, width, height, opts, color)
    }
    layer.enabled: true
    layer.effect: ShaderEffect {
        property real under: lace.under
        property var disp: lace.disp
        property size grid: Qt.size(64, 12)
        mesh: GridMesh { resolution: Qt.size(63, 11) }
        vertexShader: Qt.resolvedUrl("wave.vert.qsb")
        property size dim: Qt.size(lace.width, lace.height)
        fragmentShader: Qt.resolvedUrl("wave.frag.qsb")
    }
}
