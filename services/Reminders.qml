pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Recordatorios por temporizador de systemd.
//
// Adaptado del plugin omarchy.reminders de Ryoku. El plugin original hablaba
// con `omarchy-reminder`; aquí el backend es ~/.local/bin/caelestia-reminder,
// que es el mismo script sin las piezas de Omarchy (su notificador propio y el
// refresco del indicador de su barra).
Singleton {
    id: root

    readonly property list<var> pending: []
    readonly property int count: pending.length

    property string backend: `${Quickshell.env("HOME")}/.local/bin/caelestia-reminder`

    signal scheduled(string message, int minutes)

    function refresh(): void {
        if (!listProc.running)
            listProc.running = true;
    }

    function schedule(minutes: string, message: string): void {
        const m = parseInt(minutes, 10);
        if (!(m > 0))
            return;

        // El mensaje va como un argumento suelto, sin pasar por una shell, así
        // que no hace falta escaparlo.
        const args = [root.backend, String(m)];
        if (message && message.trim())
            args.push(message.trim());

        setProc.exec(args);
        root.scheduled(message, m);
        refreshTimer.restart();
    }

    function clearAll(): void {
        clearProc.exec([root.backend, "clear"]);
        refreshTimer.restart();
    }

    Process {
        id: setProc
    }

    Process {
        id: clearProc
    }

    Process {
        id: listProc

        command: [root.backend, "show", "--json"]

        stdout: StdioCollector {
            onStreamFinished: {
                let parsed = {};
                try {
                    parsed = JSON.parse(text);
                } catch (e) {
                    parsed = {};
                }
                root.pending = parsed.reminders ?? [];
            }
        }
    }

    // Tras programar o cancelar, systemd tarda un instante en reflejarlo en
    // list-timers; sin esta espera la lista sale igual que antes.
    Timer {
        id: refreshTimer

        interval: 400
        onTriggered: root.refresh()
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
