pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import Caelestia.State
import qs.components
import qs.services

// Avisa de que la pantalla está retenida: sin esto no hay forma de saber si
// el inhibidor quedó encendido, y es justo lo que se olvida.
//
// Si caelestia-awake programó un vencimiento, se muestra lo que falta; si está
// indefinido, un infinito. Sólo se consulta el temporizador mientras el
// inhibidor está activo, para no sondear systemd sin motivo.
Item {
    id: root

    required property ScreenState screenState

    // Segundos que faltan, o -1 si no hay vencimiento programado.
    property int remaining: -1

    readonly property string label: {
        if (remaining < 0)
            return "∞";
        if (remaining >= 3600)
            return `${Math.floor(remaining / 3600)} h ${Math.floor((remaining % 3600) / 60)} min`;
        if (remaining >= 60)
            return `${Math.ceil(remaining / 60)} min`;
        return `${remaining} s`;
    }

    visible: RuntimeState.inhibitIdle
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    onVisibleChanged: {
        if (visible)
            timerProc.running = true;
        else
            remaining = -1;
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: "coffee"
            color: Colours.palette.m3tertiary
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: Colours.palette.m3tertiary
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        // Un clic lo apaga: es lo único que se quiere hacer desde aquí.
        onClicked: RuntimeState.inhibitIdle = false
    }

    // El vencimiento se lee de la salida JSON de list-timers: ahí "next" viene
    // en microsegundos desde la época. `systemctl show` no vale aunque parezca
    // lo natural, porque formatea el valor como texto ("6h 48min 14s") en vez
    // de darlo en crudo.
    Process {
        id: timerProc

        command: ["sh", "-c", `systemctl --user list-timers --all --output=json caelestia-awake-off.timer 2>/dev/null | jq -r --argjson now "$(date +%s)" 'if length > 0 and (.[0].next // 0) > 0 then ((.[0].next / 1000000) - $now | floor) else -1 end' 2>/dev/null || echo -1`]

        stdout: StdioCollector {
            onStreamFinished: {
                const v = parseInt(text.trim(), 10);
                root.remaining = isNaN(v) || v < 0 ? -1 : v;
            }
        }
    }

    // Al activarse se consulta enseguida; después basta con refrescar cada
    // 20 s, que es resolución de sobra para una cuenta atrás en minutos.
    Timer {
        interval: 20000
        running: root.visible
        repeat: true
        onTriggered: if (!timerProc.running)
            timerProc.running = true
    }
}
