pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Panel de uso de Claude Code.
//
// Adaptado del plugin omarchy.agents de Ryoku. El original dibujaba medidores
// de cupo (ventanas de 5 h y 7 días); esos porcentajes vienen de las cabeceras
// de la API y Claude Code no los guarda en disco, así que aquí se sustituyen
// por lo que sí se puede medir: actividad diaria, sesiones y reparto por
// modelo, todo calculado de las transcripciones locales.
StyledRect {
    id: root

    required property ScreenState screenState

    function compact(n: real): string {
        if (n >= 1e9)
            return (n / 1e9).toFixed(1) + " B";
        if (n >= 1e6)
            return (n / 1e6).toFixed(1) + " M";
        if (n >= 1e3)
            return (n / 1e3).toFixed(1) + " k";
        return String(Math.round(n));
    }

    implicitWidth: 560
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: Agents.refresh()

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.large

        StyledText {
            text: "Claude Code"
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        StyledText {
            visible: !Agents.ready
            text: "Calculando el uso…"
            color: Colours.palette.m3onSurfaceVariant
        }

        // Cifras de hoy y de la ventana.
        Row {
            visible: Agents.ready
            spacing: Tokens.spacing.extraLarge

            Stat {
                label: "Hoy"
                value: `${Agents.todayMessages}`
                sub: `${root.compact(Agents.todayTokens)} tokens`
            }

            Stat {
                label: `${Agents.windowDays} días`
                value: `${Agents.totalMessages}`
                sub: `${root.compact(Agents.totalTokens)} tokens`
            }

            Stat {
                label: "Sesiones"
                value: `${Agents.sessions}`
                sub: `${Agents.activeDays} días activos`
            }
        }

        // Actividad por día: una barra por jornada, escaladas al pico.
        Item {
            visible: Agents.ready && Agents.recentDays.length > 0
            width: parent.width
            implicitHeight: 70

            Row {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: parent.height
                spacing: 3

                Repeater {
                    model: Agents.recentDays

                    Item {
                        required property var modelData

                        width: (layout.width - (Agents.recentDays.length - 1) * 3) / Agents.recentDays.length
                        height: parent.height

                        StyledRect {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            radius: Tokens.rounding.extraSmall
                            color: Colours.palette.m3primary
                            // Un mínimo de 2px para que un día flojo se vea.
                            height: Agents.peakDayMessages > 0 ? Math.max(2, parent.height * (parent.modelData.messages / Agents.peakDayMessages)) : 2
                        }
                    }
                }
            }
        }

        // Reparto por modelo. El caché domina el total por mucho, así que se
        // muestra aparte en vez de sumarlo y perder la escala de la salida.
        Repeater {
            model: Agents.models

            Row {
                required property var modelData

                width: layout.width
                spacing: Tokens.spacing.medium

                StyledText {
                    width: 170
                    elide: Text.ElideRight
                    text: modelData.model
                    color: Colours.palette.m3onSurface
                }

                StyledText {
                    text: `salida ${root.compact(modelData.output)}`
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    text: `caché ${root.compact(modelData.cacheRead)}`
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }
    }

    component Stat: Column {
        required property string label
        required property string value
        required property string sub

        spacing: 0

        StyledText {
            text: parent.label
            color: Colours.palette.m3onSurfaceVariant
        }

        StyledText {
            text: parent.value
            color: Colours.palette.m3primary
            font: Tokens.font.body.builders.large.scale(1.6).build()
        }

        StyledText {
            text: parent.sub
            color: Colours.palette.m3onSurfaceVariant
        }
    }
}
