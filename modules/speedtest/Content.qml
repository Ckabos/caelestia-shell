pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.services

// Panel de prueba de velocidad: dos diales, uno por sentido.
//
// Adaptado de los plugins omarchy.speedtest y omarchy.disk-speedtest de Ryoku,
// que compartían un mismo overlay con distintas etiquetas. Aquí se conserva esa
// idea con la propiedad `mode`, y se mantiene su comportamiento clave: abrir
// lanza una medición y cerrar la corta, para que los trabajadores no sigan
// saturando el enlace (o el disco) detrás de un panel cerrado.
StyledRect {
    id: root

    required property ScreenState screenState
    required property string mode   // "network" | "disk"

    readonly property bool isNetwork: mode === "network"
    readonly property string unit: isNetwork ? "Mbps" : "MB/s"
    readonly property string leftLabel: isNetwork ? "BAJADA" : "LECTURA"
    readonly property string rightLabel: isNetwork ? "SUBIDA" : "ESCRITURA"

    property string title: ""
    property bool running: false
    property string phase: ""
    property real leftValue: 0
    property real rightValue: 0
    property string error: ""

    // El cluster entero comparte escala, para que los dos diales se puedan
    // comparar de un vistazo. Sube de golpe al siguiente tope.
    readonly property var scaleStops: isNetwork ? [100, 250, 500, 1000, 2500] : [500, 1000, 2500, 5000, 10000]
    property real fullScale: scaleStops[0]

    function expandScale(value: real): void {
        for (let i = 0; i < scaleStops.length; i++) {
            if (value <= scaleStops[i] * 0.92) {
                if (scaleStops[i] > fullScale)
                    fullScale = scaleStops[i];
                return;
            }
        }
        fullScale = scaleStops[scaleStops.length - 1];
    }

    onLeftValueChanged: expandScale(leftValue)
    onRightValueChanged: expandScale(rightValue)

    function home(): string {
        return Quickshell.env("HOME");
    }

    function start(): void {
        error = "";
        leftValue = 0;
        rightValue = 0;
        fullScale = scaleStops[0];

        if (isNetwork) {
            titleProc.running = true;
            runPhase("down");
        } else {
            // El script mide primero escritura y luego lectura, en ese orden.
            running = true;
            phase = "write";
            diskProc.running = true;
        }
    }

    function stop(): void {
        running = false;
        phase = "";
        netProc.running = false;
        diskProc.running = false;
    }

    function runPhase(next: string): void {
        running = true;
        phase = next;
        netProc.command = [`${root.home()}/.local/bin/caelestia-network-speedtest`, next === "down" ? "down" : "up"];
        netProc.running = true;
    }

    implicitWidth: 520
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    // El Loader crea este componente al abrir el drawer y lo destruye al
    // cerrarlo, así que el ciclo de vida es el disparador. onVisibleChanged no
    // sirve: nace ya visible y esa señal no llega a emitirse.
    Component.onCompleted: start()
    Component.onDestruction: stop()

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.large

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.title || (root.isNetwork ? "Red" : "Disco")
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Tokens.spacing.extraLarge

            SpeedDial {
                label: root.leftLabel
                unit: root.unit
                value: root.leftValue
                fullScale: root.fullScale
                live: root.running && (root.isNetwork ? root.phase === "down" : root.phase === "read")
            }

            SpeedDial {
                label: root.rightLabel
                unit: root.unit
                value: root.rightValue
                fullScale: root.fullScale
                live: root.running && (root.isNetwork ? root.phase === "up" : root.phase === "write")
            }
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.error !== ""
            text: root.error
            color: Colours.palette.m3error
        }

        StyledRect {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.running
            implicitWidth: againText.implicitWidth + Tokens.padding.extraLarge * 2
            implicitHeight: againText.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3primaryContainer

            StyledText {
                id: againText

                anchors.centerIn: parent
                text: "Medir de nuevo"
                color: Colours.palette.m3onPrimaryContainer
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.start()
            }
        }
    }

    // ── Red ──────────────────────────────────────────────────────────────
    Process {
        id: netProc

        stdout: SplitParser {
            onRead: line => {
                const v = parseFloat(line);
                if (!isFinite(v) || v < 0)
                    return;
                if (root.phase === "down")
                    root.leftValue = v;
                else if (root.phase === "up")
                    root.rightValue = v;
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t)
                    root.error = t;
            }
        }

        onExited: code => {
            if (!root.running)
                return;
            if (root.phase === "down") {
                runPhase("up");
                return;
            }
            root.phase = "";
            root.running = false;
        }
    }

    Process {
        id: titleProc

        command: [`${root.home()}/.local/bin/caelestia-network-status`]

        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\t");
                if (f[0] === "wifi")
                    root.title = f[1] || "Wi-Fi";
                else if (f[0] === "ethernet")
                    root.title = "Ethernet";
            }
        }
    }

    // ── Disco ────────────────────────────────────────────────────────────
    // Una sola pasada emite las tres líneas: disk <modelo>, write N, read N.
    Process {
        id: diskProc

        command: [`${root.home()}/.local/bin/caelestia-disk-speedtest`]

        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split(/\s+/);
                if (parts[0] === "disk") {
                    root.title = parts.slice(1).join(" ");
                } else if (parts[0] === "write") {
                    root.rightValue = parseFloat(parts[1]) || 0;
                    root.phase = "read";
                } else if (parts[0] === "read") {
                    root.leftValue = parseFloat(parts[1]) || 0;
                }
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t)
                    root.error = t;
            }
        }

        onExited: {
            root.phase = "";
            root.running = false;
        }
    }
}
