pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Puente con el tema de Caelestia.
//
// El original derivaba de `Ryoku.Ui.Singletons`, que aquí no existe. En vez de
// fijar colores, se lee el mismo esquema que usa el panel
// (~/.local/state/caelestia/scheme.json), así que el editor cambia de color
// junto con el resto del sistema.
//
// Los 234 usos de `Theme` repartidos por ryoshot quedan intactos: sólo cambia
// de dónde salen los valores.
Singleton {
    id: root

    // Mapa nombre -> color del esquema en disco. Vacío hasta que carga, por eso
    // cada propiedad lleva su valor de respaldo.
    property var palette: ({})

    function c(name: string, fallback: string): color {
        const hex = root.palette[name];
        return hex ? `#${hex}` : fallback;
    }

    readonly property color accent: c("primary", "#c2c1ff")
    readonly property color accentInk: c("onPrimary", "#2a2a5f")
    readonly property color panelSolid: c("surfaceContainerHigh", "#26262c")
    readonly property color panel: Qt.rgba(panelSolid.r, panelSolid.g, panelSolid.b, 0.92)
    readonly property color hair: c("outlineVariant", "#48464f")

    readonly property color ink: c("onSurface", "#e5e1e9")
    readonly property color inkDim: c("onSurfaceVariant", "#c9c5d0")
    readonly property color inkFaint: c("outline", "#938f99")

    readonly property color scrim: Qt.rgba(0, 0, 0, 0.62)
    readonly property color danger: c("error", "#ffb4ab")

    readonly property color hover: Qt.rgba(ink.r, ink.g, ink.b, 0.10)
    readonly property color press: Qt.rgba(ink.r, ink.g, ink.b, 0.16)
    readonly property color field: Qt.rgba(ink.r, ink.g, ink.b, 0.05)

    // Los colores de dibujo tienen que reconocerse sea cual sea el fondo, así
    // que son literales y no salen de la paleta. Sólo el primero sigue al tema.
    readonly property var swatches: [accent, "#ffffff", "#111111", "#e23b3b", "#f2c14e", "#5bbf73", "#4f8fe0", "#b06fe0"]

    // Una censura no puede recolorearse con la paleta: una captura compartida
    // después se vería distinta de la que se revisó antes de enviarla.
    readonly property color redactSolid: "#121216"

    readonly property string ui: "Rubik"
    readonly property string mono: "CaskaydiaCove NF"
    readonly property string jp: "Rubik"

    readonly property int radius: 16
    readonly property int snap: 8
    readonly property int move: 120

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed?.colours)
                    root.palette = parsed.colours;
            } catch (e) {
                // Se queda con los valores de respaldo.
            }
        }
    }
}
