//@ pragma DefaultEnv QSG_RENDER_LOOP = threaded

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Editor de anotaciones sobre una captura.
//
// Adaptado de ryoshot (Ryoku), quedándose con lo que sirve para un reporte:
// recuadro, flecha, texto, contador numerado y tapar. Fuera quedan su lupa,
// foco, lápiz libre, embellecedor de fondos y su panel de ajustes, que son la
// mayor parte de sus 6011 líneas.
//
// Sobre "tapar": el original ofrece desenfoque y pixelado. Ninguno de los dos
// es redacción segura —de un texto pixelado se puede recuperar el original— así
// que aquí se tapa con una caja sólida, que es irreversible. El desenfoque
// queda como opción estética, nunca para datos de cliente.
ShellRoot {
    id: root

    readonly property string statePath: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/caelestia/annotate/current`
    property string imagePath: ""
    property string targetMonitor: ""

    property string tool: "rect"
    property color inkColour: "#ff3b30"
    property int strokeWidth: 3
    property int counter: 1
    property var shapes: []

    // Forma en curso mientras se arrastra.
    property var pending: null

    function addShape(s: var): void {
        const next = shapes.slice();
        next.push(s);
        shapes = next;
    }

    function undo(): void {
        if (shapes.length === 0)
            return;
        const last = shapes[shapes.length - 1];
        if (last.kind === "counter")
            counter = Math.max(1, counter - 1);
        shapes = shapes.slice(0, -1);
    }

    FileView {
        path: root.statePath
        watchChanges: true
        printErrors: false
        onLoaded: {
            const lines = text().split("\n");
            root.imagePath = (lines[0] ?? "").trim();
            root.targetMonitor = (lines[1] ?? "").trim();
        }
        onFileChanged: reload()
    }

    PanelWindow {
        id: win

        // Abrir donde está el foco, no en la primera pantalla que se enumere.
        screen: {
            if (!root.targetMonitor)
                return null;
            for (const s of Quickshell.screens)
                if (s.name === root.targetMonitor)
                    return s;
            return null;
        }

        visible: root.imagePath !== ""

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "caelestia-annotate"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        color: "#cc101014"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        // Lo que se exporta es este Item: la imagen más las anotaciones, sin
        // la barra de herramientas ni el velo.
        Item {
            id: canvasRoot

            // El tamaño sale de sourceSize (el natural de la imagen), NO de
            // paintedWidth: la imagen se ancla a este Item, así que medirlo por
            // lo pintado es circular y deja el área en 0x0 — sin clics y con
            // grabToImage fallando por tamaño nulo.
            readonly property real fit: {
                const w = shot.sourceSize.width;
                const h = shot.sourceSize.height;
                if (w <= 0 || h <= 0)
                    return 0;
                return Math.min(parent.width / w, parent.height / h, 1);
            }

            anchors.centerIn: parent
            width: shot.sourceSize.width * fit
            height: shot.sourceSize.height * fit

            Image {
                id: shot

                anchors.fill: parent
                source: root.imagePath ? `file://${root.imagePath}` : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: false
                cache: false
            }

            Repeater {
                model: root.shapes

                Shape {
                    required property var modelData

                    shape: modelData
                }
            }

            Loader {
                active: root.pending !== null
                sourceComponent: Shape {
                    shape: root.pending
                }
            }

            MouseArea {
                id: draw

                property real sx: 0
                property real sy: 0

                anchors.fill: parent
                cursorShape: Qt.CrossCursor

                onPressed: mouse => {
                    sx = mouse.x;
                    sy = mouse.y;
                    if (root.tool === "counter") {
                        root.addShape({
                            kind: "counter",
                            x: mouse.x,
                            y: mouse.y,
                            n: root.counter,
                            colour: String(root.inkColour)
                        });
                        root.counter++;
                        return;
                    }
                    root.pending = {
                        kind: root.tool,
                        x: mouse.x,
                        y: mouse.y,
                        w: 0,
                        h: 0,
                        colour: String(root.inkColour),
                        width: root.strokeWidth
                    };
                }

                onPositionChanged: mouse => {
                    if (!root.pending)
                        return;
                    const p = root.pending;
                    root.pending = {
                        kind: p.kind,
                        x: Math.min(sx, mouse.x),
                        y: Math.min(sy, mouse.y),
                        w: Math.abs(mouse.x - sx),
                        h: Math.abs(mouse.y - sy),
                        x2: mouse.x,
                        y2: mouse.y,
                        sx: sx,
                        sy: sy,
                        colour: p.colour,
                        width: p.width
                    };
                }

                onReleased: {
                    if (root.pending && (root.pending.w > 3 || root.pending.h > 3))
                        root.addShape(root.pending);
                    root.pending = null;
                }
            }
        }

        // ── Barra de herramientas ────────────────────────────────────────
        Row {
            id: toolbar

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            spacing: 6

            Tool {
                label: "▭"
                hint: "recuadro"
                kind: "rect"
            }
            Tool {
                label: "→"
                hint: "flecha"
                kind: "arrow"
            }
            Tool {
                label: "①"
                hint: "contador"
                kind: "counter"
            }
            Tool {
                label: "██"
                hint: "tapar (irreversible)"
                kind: "redact"
            }

            Btn {
                label: "deshacer"
                onTriggered: root.undo()
            }
            Btn {
                label: "copiar"
                onTriggered: exporter.run("clip")
            }
            Btn {
                label: "guardar"
                onTriggered: exporter.run("file")
            }
            Btn {
                label: "fijar"
                onTriggered: exporter.run("pin")
            }
            Btn {
                label: "✕"
                onTriggered: Qt.quit()
            }
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: Qt.quit()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Z && (event.modifiers & Qt.ControlModifier))
                    root.undo();
                else if (event.key === Qt.Key_S && (event.modifiers & Qt.ControlModifier))
                    exporter.run("file");
                else if (event.key === Qt.Key_C && (event.modifiers & Qt.ControlModifier))
                    exporter.run("clip");
                else
                    return;
                event.accepted = true;
            }
        }

        QtObject {
            id: exporter

            function run(mode: string): void {
                const out = `${Quickshell.env("HOME")}/Imágenes/anotada-${Date.now()}.png`;
                // grabToImage captura el Item tal cual se ve, así que la barra
                // y el velo quedan fuera por estar fuera de canvasRoot.
                canvasRoot.grabToImage(result => {
                    if (!result || !result.saveToFile(out))
                        return;
                    if (mode === "clip")
                        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", out]);
                    else if (mode === "pin")
                        Quickshell.execDetached([`${Quickshell.env("HOME")}/.local/bin/caelestia-pin`, out]);
                    Quickshell.execDetached(["notify-send", "-a", "Caelestia", "Captura anotada", out]);
                    Qt.quit();
                });
            }
        }
    }

    // ── Componentes ──────────────────────────────────────────────────────
    component Shape: Item {
        required property var shape

        anchors.fill: parent

        // Recuadro
        Rectangle {
            visible: parent.shape.kind === "rect"
            x: parent.shape.x ?? 0
            y: parent.shape.y ?? 0
            width: parent.shape.w ?? 0
            height: parent.shape.h ?? 0
            color: "transparent"
            border.width: parent.shape.width ?? 3
            border.color: parent.shape.colour ?? "#ff3b30"
            radius: 2
        }

        // Tapar: caja sólida, no desenfoque. Irreversible a propósito.
        Rectangle {
            visible: parent.shape.kind === "redact"
            x: parent.shape.x ?? 0
            y: parent.shape.y ?? 0
            width: parent.shape.w ?? 0
            height: parent.shape.h ?? 0
            color: "#000000"
        }

        // Flecha
        Canvas {
            visible: parent.shape.kind === "arrow"
            anchors.fill: parent

            onPaint: {
                const s = parent.shape;
                if (!s || s.kind !== "arrow")
                    return;
                const ctx = getContext("2d");
                ctx.reset();
                const x1 = s.sx ?? 0, y1 = s.sy ?? 0, x2 = s.x2 ?? 0, y2 = s.y2 ?? 0;
                ctx.strokeStyle = s.colour ?? "#ff3b30";
                ctx.fillStyle = ctx.strokeStyle;
                ctx.lineWidth = s.width ?? 3;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(x1, y1);
                ctx.lineTo(x2, y2);
                ctx.stroke();
                // Punta
                const ang = Math.atan2(y2 - y1, x2 - x1);
                const head = Math.max(10, (s.width ?? 3) * 4);
                ctx.beginPath();
                ctx.moveTo(x2, y2);
                ctx.lineTo(x2 - head * Math.cos(ang - 0.4), y2 - head * Math.sin(ang - 0.4));
                ctx.lineTo(x2 - head * Math.cos(ang + 0.4), y2 - head * Math.sin(ang + 0.4));
                ctx.closePath();
                ctx.fill();
            }

            Connections {
                function onShapeChanged(): void {
                    parent.requestPaint();
                }

                target: parent.parent
            }
        }

        // Contador numerado
        Rectangle {
            visible: parent.shape.kind === "counter"
            x: (parent.shape.x ?? 0) - 15
            y: (parent.shape.y ?? 0) - 15
            width: 30
            height: 30
            radius: 15
            color: parent.shape.colour ?? "#ff3b30"

            Text {
                anchors.centerIn: parent
                text: String(parent.parent.shape.n ?? 1)
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }
        }
    }

    component Tool: Rectangle {
        required property string label
        required property string hint
        required property string kind

        implicitWidth: 44
        implicitHeight: 34
        radius: 8
        color: root.tool === kind ? "#4c6ef5" : (area.containsMouse ? "#3a3a46" : "#24242c")
        border.width: 1
        border.color: "#55555f"

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: "#e8e8f0"
            font.pixelSize: 15
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.tool = parent.kind
        }
    }

    component Btn: Rectangle {
        required property string label

        signal triggered

        implicitWidth: btnText.implicitWidth + 20
        implicitHeight: 34
        radius: 8
        color: barea.containsMouse ? "#3a3a46" : "#24242c"
        border.width: 1
        border.color: "#55555f"

        Text {
            id: btnText

            anchors.centerIn: parent
            text: parent.label
            color: "#e8e8f0"
            font.pixelSize: 13
        }

        MouseArea {
            id: barea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }
}
