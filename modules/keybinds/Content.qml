pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Hoja de atajos: las combinaciones agrupadas por las secciones del propio
// keybinds.lua, con su descripción cuando la tiene.
//
// Va en dos columnas porque son más de cien: en una sola no caben en pantalla
// y habría que desplazarse, que es justo lo que no quieres de una chuleta.
StyledRect {
    id: root

    required property ScreenState screenState

    // Las secciones repartidas en columnas por número de atajos, no por
    // cantidad de secciones, para que queden parejas de alto. Con dos columnas
    // los 104 atajos no cabían de alto y la última sección quedaba cortada.
    readonly property int numColumnas: 3

    readonly property var columnas: {
        const cols = [];
        const pesos = [];
        for (let i = 0; i < root.numColumnas; i++) {
            cols.push([]);
            pesos.push(0);
        }
        for (const c of Keybinds.categories) {
            let menor = 0;
            for (let i = 1; i < pesos.length; i++)
                if (pesos[i] < pesos[menor])
                    menor = i;
            cols[menor].push(c);
            pesos[menor] += (c.atajos?.length ?? 0) + 2; // la cabecera también ocupa
        }
        return cols;
    }

    implicitWidth: 1320
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: Keybinds.reload()

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        StyledText {
            text: `Atajos de teclado  ·  ${Keybinds.count}`
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        StyledText {
            visible: Keybinds.error.length > 0
            text: Keybinds.error
            color: Colours.palette.m3error
        }

        StyledText {
            visible: Keybinds.loading && Keybinds.count === 0
            text: "Leyendo keybinds.lua…"
            color: Colours.palette.m3onSurfaceVariant
        }

        Row {
            spacing: Tokens.spacing.extraLarge

            Repeater {
                model: root.columnas

                Column {
                    id: columna

                    required property var modelData

                    width: (root.width - Tokens.padding.extraLarge * 2 - Tokens.spacing.extraLarge * (root.numColumnas - 1)) / root.numColumnas
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: columna.modelData

                        Column {
                            id: seccion

                            required property var modelData

                            width: parent.width
                            spacing: Tokens.spacing.extraSmall

                            StyledText {
                                text: seccion.modelData.nombre
                                color: Colours.palette.m3primary
                                font: Tokens.font.body.builders.medium.build()
                            }

                            Repeater {
                                model: seccion.modelData.atajos

                                Item {
                                    id: fila

                                    required property var modelData

                                    width: parent.width
                                    implicitHeight: Math.max(teclas.implicitHeight, desc.implicitHeight)

                                    StyledText {
                                        id: teclas

                                        anchors.left: parent.left
                                        width: parent.width * 0.46
                                        text: (fila.modelData.teclas ?? []).join(" + ")
                                        color: Colours.palette.m3onSurface
                                        elide: Text.ElideRight
                                    }

                                    StyledText {
                                        id: desc

                                        anchors.left: teclas.right
                                        anchors.right: parent.right
                                        text: fila.modelData.descripcion ?? ""
                                        color: Colours.palette.m3onSurfaceVariant
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
