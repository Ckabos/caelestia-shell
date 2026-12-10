pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Reloj mundial.
//
// Adaptado del plugin omarchy.elsewhen de Ryoku: se conserva su catálogo de
// ciudades y el marcar día y noche con la posición real del sol, no con un
// rango de horas. Queda fuera el globo 3D, que es la mitad de sus 5334 líneas.
//
// El cálculo vive en un script porque QML no convierte zonas horarias; en
// Python zoneinfo lo hace bien, con horario de verano incluido.
Singleton {
    id: root

    readonly property list<var> cities: []

    function refresh(): void {
        if (!proc.running)
            proc.running = true;
    }

    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-worldclock`]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.cities = JSON.parse(text).cities ?? [];
                } catch (e) {
                    root.cities = [];
                }
            }
        }
    }

    // Al minuto: es la resolución que muestra el panel.
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
