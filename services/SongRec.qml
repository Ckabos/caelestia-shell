pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Reconocimiento de la canción que suena.
//
// El trabajo pesado lo hace ~/.local/bin/caelestia-songrec, que graba del
// monitor de la salida y consulta a songrec. Aquí sólo se lleva el estado para
// que el panel sepa qué pintar.
Singleton {
    id: root

    // idle | listening | found | failed
    property string state: "idle"
    property string title: ""
    property string artist: ""

    readonly property bool busy: state === "listening"

    function start(): void {
        if (root.busy)
            return;
        root.title = "";
        root.artist = "";
        root.state = "listening";
        proc.running = true;
    }

    function stop(): void {
        if (proc.running)
            proc.running = false;
        root.state = "idle";
    }

    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-songrec`, "-j", "-t", "40"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const r = JSON.parse(text);
                    if (r?.ok) {
                        root.title = r.titulo ?? "";
                        root.artist = r.artista ?? "";
                        root.state = "found";
                        return;
                    }
                } catch (e) {
                // Sin JSON válido se trata como fallo, igual que si no hubiera
                // coincidencia: para el panel el caso es el mismo.
                }
                root.state = "failed";
            }
        }

        onExited: code => {
            // El script devuelve 1 cuando se agota el tiempo sin coincidencia;
            // el estado ya lo fijó el colector, así que sólo se cubre el caso
            // de que ni siquiera llegara a escribir.
            if (root.state === "listening")
                root.state = code === 0 ? "found" : "failed";
        }
    }
}
