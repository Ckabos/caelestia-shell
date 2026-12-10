pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Estado de Dropbox.
//
// Adaptado del plugin omarchy.dropbox de Ryoku. Su backend (status.py) no
// tenía nada de Omarchy y se porta tal cual; esto sólo lo envuelve.
Singleton {
    id: root

    property bool installed: false
    property bool running: false
    property bool authenticated: false
    property string statusText: "Comprobando…"
    property string plan: ""
    property real usedBytes: 0
    property real quotaBytes: 0
    property real usagePercent: 0
    property bool quotaKnown: false
    readonly property list<var> files: []

    function refresh(): void {
        if (!proc.running)
            proc.running = true;
    }

    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-dropbox-status`]

        stdout: StdioCollector {
            onStreamFinished: {
                let d = {};
                try {
                    d = JSON.parse(text);
                } catch (e) {
                    root.statusText = "No se pudo leer el estado";
                    return;
                }
                root.installed = !!d.installed;
                root.running = !!d.running;
                root.authenticated = !!d.authenticated;
                root.statusText = d.statusText || "";
                root.plan = d.plan || "";
                root.usedBytes = d.usedBytes ?? 0;
                root.quotaBytes = d.quotaBytes ?? 0;
                root.usagePercent = d.usagePercent ?? 0;
                root.quotaKnown = !!d.quotaKnown;
                root.files = d.files ?? [];
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
