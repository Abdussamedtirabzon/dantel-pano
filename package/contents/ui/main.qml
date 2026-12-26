import QtQuick
import org.kde.plasma.plasmoid
import org.kde.layershell 1.0 as LayerShell
import "cloth.js" as Cloth
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    readonly property var cfg: Plasmoid.configuration
    property string status: "Bir şey kopyala…"
    property string last: ""
    signal added()
    readonly property string cmd: "sh '" + decodeURIComponent(Qt.resolvedUrl("../code/clip.sh").toString().slice(7)) + "'"
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    function flip(k) { Plasmoid.configuration[k] = !Plasmoid.configuration[k] }

    ListModel { id: history }
    property bool touching: false
    property bool loaded: false
    Component.onCompleted: sh.connectSource(cmd + " list")     // kayıtlı geçmişi yükle
    function clearAll() { history.clear(); sh.connectSource(cmd + " clear") }
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: root.cfg.onTop ? "Danteli masaüstüne al" : "Danteli uygulamaların üstünde göster"; onTriggered: root.flip("onTop") }
    ]
    Connections { target: Plasmoid; function onActivated() { root.touching = !root.touching } }
    function copy(src) { last = src; sh.connectSource(cmd + " copy '" + src.replace(/'/g, "'\\''") + "'") }
    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.cmd + " list") {
                for (const rec of data.stdout.split("\x1e")) {
                    const i = rec.indexOf("\n"), j = rec.indexOf("\n", i + 1)
                    if (j > 0) history.append({ kind: rec.slice(0, i), src: rec.slice(i + 1, j), value: rec.slice(j + 1) })
                }
                if (history.count) root.last = history.get(0).src
                root.loaded = true
                return
            }
            const out = data.stdout, a = out.indexOf("\n"), b = out.indexOf("\n", a + 1)
            const kind = out.slice(0, a), src = out.slice(a + 1, b), value = out.slice(b + 1)
            if (kind === "NOTOOL") root.status = "wl-clipboard kurulu değil"
            else if (kind === "OLD") root.status = "Pano izlenemiyor (wl-clipboard 2.3+ gerekli)"
            else if (a < 0 || b < 0) { if (data.stderr) root.status = data.stderr }
            else if (src !== root.last) {
                root.last = src
                for (let i = history.count - 1; i >= 0; i--) if (history.get(i).src === src) history.remove(i)
                history.insert(0, { kind: kind, src: src, value: value })
                if (history.count > 30) history.remove(30)
                root.added()
            }
        }
    }
    Timer {
        interval: 1200; repeat: true; triggeredOnStart: true
        running: root.cfg.followClip && root.loaded
        onTriggered: sh.connectSource(root.cmd)
    }

    fullRepresentation: Item {
        implicitWidth: 240; implicitHeight: 60
        PC3.Button { anchors.centerIn: parent; text: "Dantel Pano ayarları"; onClicked: Plasmoid.internalAction("configure").trigger() }
        Window {                        // uygulamaların üstünde kalan küçük el düğmesi
            property bool ready: false
            visible: ready && root.cfg.onTop
            Component.onCompleted: ready = true
            color: "transparent"; width: 44; height: 44; flags: Qt.FramelessWindowHint
            LayerShell.Window.scope: "dantelpano-el"
            LayerShell.Window.anchors: LayerShell.Window.AnchorRight
            LayerShell.Window.layer: LayerShell.Window.LayerTop
            LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
            LayerShell.Window.margins.right: 14
            PC3.Button { anchors.fill: parent; text: root.touching ? "✕" : "🖐"; opacity: hovered ? 1 : 0.55; onClicked: root.touching = !root.touching }
        }
        Window {                        // dantel şeridi: üst çubuğun hemen altında
            property bool ready: false
            visible: ready
            Component.onCompleted: ready = true
            color: "transparent"
            width: Screen.width; height: root.cfg.bandHeight
            flags: Qt.FramelessWindowHint | (root.cfg.onTop && !root.touching ? Qt.WindowTransparentForInput : 0)
            LayerShell.Window.scope: "dantelpano"
            LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
            LayerShell.Window.layer: root.cfg.onTop ? LayerShell.Window.LayerTop : LayerShell.Window.LayerBottom
            LayerShell.Window.exclusionZone: 0
            LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
            LayerShell.Window.margins.top: root.cfg.topOffset
        Item {
        id: view
        anchors.fill: parent
        opacity: root.cfg.onTop ? root.cfg.topOpacity / 100 : 1
        readonly property real panoW: width * root.cfg.panoWidth / 100
        readonly property real panoH: height * 0.45
        readonly property real cardY: height * root.cfg.cardY / 100
        readonly property bool shown: !root.cfg.panoHidden
        property real under: root.cfg.underLace ? 1 : 0
        Behavior on under { NumberAnimation { duration: 700 } }
        property var sim: Cloth.make()
        property bool awake: false
        property point pull
        property real acc: 0
        readonly property real sx: width / (Cloth.NX - 1)
        readonly property real sy: height / (Cloth.NY - 1)
        function rubber(v, m) { return m * Math.tanh(v / m) }   // çektikçe artan direnç
        HoverHandler { id: hover }
        MouseArea {
            width: parent.width; height: parent.height * 0.85
            hoverEnabled: true; preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property point start
            property point last: Qt.point(-1, -1)
            onPressed: e => {
                view.pull = Qt.point(0, 0)
                if (!Cloth.grab(view.sim, e.x, e.y, view.sx, view.sy)) { e.accepted = false; return }
                start = Qt.point(e.x, e.y); view.awake = true
            }
            onPositionChanged: e => {
                if (pressed) view.pull = Qt.point(view.rubber(e.x - start.x, 120), view.rubber(e.y - start.y, e.y < start.y ? 200 : 90))
                else if (last.x >= 0) Cloth.brush(view.sim, e.x, e.y, view.rubber(e.x - last.x, 15), view.rubber(e.y - last.y, 15), view.sx, view.sy)
                last = Qt.point(e.x, e.y); view.awake = true
            }
            onReleased: view.sim.held = []
            onCanceled: view.sim.held = []
            onExited: last = Qt.point(-1, -1)
        }
        FrameAnimation {
            running: view.awake
            onTriggered: {
                view.acc = Math.min(view.acc + frameTime, 0.034)
                let m = 1
                while (view.acc >= 1/120) { m = Cloth.step(view.sim, view.sx, view.sy, view.pull.x, view.pull.y, 1/120); view.acc -= 1/120 }
                if (m < 0.4 && view.sim.held.length === 0) { view.sim = Cloth.make(); view.awake = false }
                dispCanvas.requestPaint()
            }
        }
        Canvas {
            id: dispCanvas
            width: Cloth.NX; height: Cloth.NY
            onPaint: Cloth.encode(getContext("2d"), view.sim, view.sx, view.sy)
        }
        ShaderEffectSource { id: dispTex; sourceItem: dispCanvas; hideSource: true; visible: false; textureSize: Qt.size(Cloth.NX, Cloth.NY) }
        LaceCanvas {
            anchors.fill: parent
            opts: ({ model: root.cfg.model, motif: root.cfg.motif, mesh: root.cfg.mesh, cell: root.cfg.cell, thread: root.cfg.thread,
                     extent: root.cfg.extent / 100, frame: root.cfg.frame && view.shown, pw: view.panoW, ph: view.panoH, py: view.cardY })
            color: "" + root.cfg.laceColor
            under: view.under; disp: dispTex
        }
        Item {
        id: cardLayer
        z: root.cfg.underLace ? -1 : 0        // -1: dantelin gerçekten altında
        anchors.fill: parent
        ListView {
            id: strip
            visible: view.shown && root.cfg.followClip
            width: Math.max(0, Math.min(view.width - 20, history.count * (view.panoH + 10) - 10)); height: view.panoH
            x: (view.width - width) / 2
            y: root.cfg.underLace ? 0 : view.cardY
            Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
            Behavior on contentX { NumberAnimation { duration: 250 } }
            orientation: ListView.Horizontal; spacing: 10; clip: true; interactive: false
            model: history
            delegate: Rectangle {
                id: card
                required property string kind
                required property string src
                required property string value
                width: strip.height; height: strip.height
                scale: click.containsMouse ? 1 : 0.93
                Behavior on scale { NumberAnimation { duration: 150 } }
                radius: 10; color: "#d0202028"; border.width: 2; border.color: root.cfg.laceColor
                Image {
                    anchors.fill: parent; anchors.margins: 8; asynchronous: true; sourceSize.width: 500
                    source: card.kind === "IMG" ? card.value : ""; fillMode: Image.PreserveAspectFit
                }
                Text {
                    anchors.fill: parent; anchors.margins: 10
                    visible: card.kind === "TXT"; text: card.value; textFormat: Text.PlainText
                    color: root.cfg.textColor; font.pixelSize: 24; minimumPixelSize: 13
                    fontSizeMode: Text.Fit; wrapMode: Text.Wrap; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                }
                Timer { id: done; interval: 1200 }
                PC3.Button { anchors.centerIn: parent; visible: done.running; text: "Kopyalandı ✓" }
                MouseArea {
                    id: click
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    enabled: !root.cfg.underLace
                    onClicked: { root.copy(card.src); done.restart() }
                }
            }
        }
        Connections { target: root; function onAdded() { strip.positionViewAtBeginning() } }
        MouseArea {
            anchors.fill: strip; visible: strip.visible; acceptedButtons: Qt.NoButton
            onWheel: w => {
                const max = strip.originX + Math.max(0, strip.contentWidth - strip.width)
                const to = strip.contentX - (w.angleDelta.y + w.angleDelta.x) / 120 * (strip.height + 10)
                strip.contentX = Math.max(strip.originX, Math.min(max, to))
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: view.cardY; width: view.width * 0.4
            visible: strip.visible && history.count === 0
            text: root.status; color: root.cfg.textColor; font.pixelSize: 20; wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter; style: Text.Outline; styleColor: "black"
        }
        Column {
            visible: view.shown && !root.cfg.followClip && root.cfg.panoMode > 0
            x: view.width * 0.25; y: view.cardY; width: view.width * 0.5; height: view.panoH
            Image {
                visible: root.cfg.panoMode >= 2 && root.cfg.image !== ""
                width: parent.width; height: parent.height * (root.cfg.panoMode === 3 ? 0.65 : 1)
                source: root.cfg.image; fillMode: Image.PreserveAspectFit
            }
            Text {
                visible: root.cfg.panoMode !== 2
                width: parent.width; height: parent.height * (root.cfg.panoMode === 3 ? 0.35 : 1)
                text: root.cfg.message; color: root.cfg.textColor
                font.family: root.cfg.fontFamily; font.pixelSize: root.cfg.fontSize
                fontSizeMode: Text.Fit; wrapMode: Text.Wrap; style: Text.Outline; styleColor: "#80000000"
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
        }
        }
        Row {
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            spacing: 8; opacity: hover.hovered ? 1 : 0.3
            visible: !root.cfg.onTop || root.touching
            PC3.Button { text: root.cfg.onTop ? "Masaüstüne al" : "Üstte tut"; onClicked: root.flip("onTop") }
            PC3.Button { text: "⚙"; onClicked: Plasmoid.internalAction("configure").trigger() }
            PC3.Button { text: root.cfg.panoHidden ? "Göster" : "Gizle"; onClicked: root.flip("panoHidden") }
            PC3.Button { text: root.cfg.underLace ? "Dantelin üstüne al" : "Dantelin altına sakla"; onClicked: root.flip("underLace") }
            PC3.Button { text: root.cfg.followClip ? "Kendi yazıma dön" : "Kopyaları göster"; onClicked: root.flip("followClip") }
            PC3.Button { text: "Geçmişi temizle"; visible: root.cfg.followClip; onClicked: root.clearAll() }
        }
    }
        }
    }
}
