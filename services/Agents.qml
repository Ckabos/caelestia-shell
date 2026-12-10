pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Uso de Claude Code.
//
// Adaptado del plugin omarchy.agents de Ryoku, que leía un archivo de caché
// que aquí no existe. El backend propio (caelestia-agent-usage) resume las
// transcripciones locales, que siempre están al día.
Singleton {
    id: root

    property var record: ({})
    readonly property bool ready: !!record.updatedAt

    readonly property int todayMessages: record.todayMessages ?? 0
    readonly property real todayTokens: record.todayTokens ?? 0
    readonly property int totalMessages: record.totalMessages ?? 0
    readonly property real totalTokens: record.totalTokens ?? 0
    readonly property int sessions: record.sessions ?? 0
    readonly property int activeDays: record.activeDays ?? 0
    readonly property int windowDays: record.windowDays ?? 30
    readonly property list<var> recentDays: record.recentDays ?? []
    readonly property list<var> models: record.models ?? []

    // Pico de los últimos días, para escalar el gráfico de barras.
    readonly property real peakDayMessages: {
        let max = 0;
        for (const d of recentDays)
            if ((d.messages ?? 0) > max)
                max = d.messages;
        return max;
    }

    function refresh(): void {
        if (!proc.running)
            proc.running = true;
    }

    // Recorrer un mes de transcripciones cuesta ~1s, así que no se sondea
    // seguido: se refresca al abrir el panel y cada 5 minutos.
    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-agent-usage`, "--days", "30"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.record = JSON.parse(text);
                } catch (e) {
                    root.record = {};
                }
            }
        }
    }

    Timer {
        interval: 300000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
