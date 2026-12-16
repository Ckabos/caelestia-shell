pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Datos del compositor para el modo "elegir ventana": ryoshot necesita saber
// dónde está cada ventana para dibujar el recuadro de selección encima.
//
// En Ryoku esto era un servicio genérico; aquí se resuelve con Hyprland, que
// es lo que corre en esta máquina.
Singleton {
    id: root

    // Hyprland sí informa de la geometría de las ventanas. Si algún día se
    // usara un compositor que no lo haga, poniendo esto en false ryoshot
    // desactiva el modo ventana solo y deja región y pantalla.
    readonly property var caps: ({
            windowGeometry: true
        })

    // Pantallas con su espacio de trabajo activo, para quedarse sólo con las
    // ventanas que de verdad se están viendo.
    readonly property var outputs: Hyprland.monitors.values.map(m => ({
                name: m.name,
                activeWorkspace: m.activeWorkspace?.id ?? null
            }))

    // Geometría en coordenadas globales. `focusOrder` ordena el apilado: al
    // solaparse dos ventanas, ryoshot elige la que está por delante.
    readonly property var windows: Hyprland.toplevels.values.map(t => ({
                workspace: t.workspace?.id ?? null,
                x: t.lastIpcObject?.at?.[0] ?? 0,
                y: t.lastIpcObject?.at?.[1] ?? 0,
                width: t.lastIpcObject?.size?.[0] ?? 0,
                height: t.lastIpcObject?.size?.[1] ?? 0,
                focusOrder: t.lastIpcObject?.focusHistoryID ?? 0
            }))
}
