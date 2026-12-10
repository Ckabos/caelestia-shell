pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.services

// Comparte la Wi-Fi conectada como código QR.
//
// Adaptado del plugin omarchy.wifiqr de Ryoku. Se conserva su formato de
// intercambio —una cabecera "meta\tiface\tseguridad\tssid" y luego la matriz
// de 0/1— y su criterio de no dibujar nada si la matriz viene malformada,
// antes que mostrar un código que no se puede escanear.
//
// Dos cambios respecto al original: la matriz se pinta en un Canvas en vez de
// con un Repeater (son 37x37 = 1369 celdas), y la contraseña NO se muestra de
// entrada: hay que pulsar para revelarla.
StyledRect {
    id: root

    required property ScreenState screenState

    property string iface: ""
    property string security: ""
    property string ssid: ""
    property var matrix: []
    property string error: ""
    property string password: ""
    property bool passwordShown: false

    function parseOutput(raw: string): void {
        const lines = raw.trim().split(/\r?\n/).filter(l => l !== "");
        if (lines.length > 0 && lines[0].startsWith("meta\t")) {
            const f = lines.shift().split("\t");
            root.iface = f[1] ?? "";
            root.security = f[2] ?? "";
            // El SSID va el último justamente porque puede contener tabulador.
            root.ssid = f.slice(3).join("\t");
        }

        // Una matriz que no es cuadrada o trae algo que no sea 0/1 se descarta
        // entera: mejor nada que un QR ilegible.
        const size = lines.length > 0 ? lines[0].length : 0;
        if (size === 0 || size !== lines.length || lines.some(l => l.length !== size || !/^[01]+$/.test(l))) {
            root.matrix = [];
            return;
        }
        root.matrix = lines;
    }

    implicitWidth: 360
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: qrProc.running = true

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.ssid || "Wi-Fi"
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.security !== ""
            text: `${root.security} · ${root.iface}`
            color: Colours.palette.m3onSurfaceVariant
        }

        // El QR necesita fondo claro y módulos oscuros para que lo lea
        // cualquier cámara, así que no sigue el tema.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.matrix.length > 0
            width: 260
            height: 260
            radius: Tokens.rounding.small
            color: "white"

            Canvas {
                id: canvas

                anchors.fill: parent
                anchors.margins: 10

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    const n = root.matrix.length;
                    if (n === 0)
                        return;
                    const cell = width / n;
                    ctx.fillStyle = "black";
                    for (let y = 0; y < n; y++) {
                        const row = root.matrix[y];
                        for (let x = 0; x < n; x++)
                            if (row[x] === "1")
                                ctx.fillRect(Math.floor(x * cell), Math.floor(y * cell), Math.ceil(cell), Math.ceil(cell));
                    }
                }

                Connections {
                    function onMatrixChanged(): void {
                        canvas.requestPaint();
                    }

                    target: root
                }
            }
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.error !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.error
            color: Colours.palette.m3error
        }

        // La contraseña va oculta hasta que se pide: este panel se abre para
        // enseñárselo a alguien, y no siempre se quiere enseñar también la clave.
        StyledRect {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.matrix.length > 0
            implicitWidth: pwText.implicitWidth + Tokens.padding.extraLarge * 2
            implicitHeight: pwText.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh

            StyledText {
                id: pwText

                anchors.centerIn: parent
                text: root.passwordShown ? (root.password || "sin contraseña") : "Mostrar contraseña"
                color: Colours.palette.m3onSurface
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.passwordShown) {
                        root.passwordShown = false;
                        return;
                    }
                    if (root.password)
                        root.passwordShown = true;
                    else if (root.iface)
                        pwProc.running = true;
                }
            }
        }
    }

    Process {
        id: qrProc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-network-qr`, "--meta"]

        stdout: StdioCollector {
            onStreamFinished: root.parseOutput(text)
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t)
                    root.error = t;
            }
        }
    }

    Process {
        id: pwProc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-network-password`, root.iface]

        stdout: StdioCollector {
            onStreamFinished: {
                root.password = text.trim();
                root.passwordShown = root.password !== "";
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t)
                    root.error = t;
            }
        }
    }
}
