pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Reloj mundial: una fila por ciudad con su hora, desfase y si allí es de día.
// Las ciudades se eligen en ~/.config/caelestia/worldclock.json, una lista de
// zonas horarias ("Europe/Madrid", ...).
StyledRect {
    id: root

    required property ScreenState screenState

    implicitWidth: 420
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: WorldClock.refresh()

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        StyledText {
            text: "Reloj mundial"
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        StyledText {
            visible: WorldClock.cities.length === 0
            text: "Sin ciudades configuradas"
            color: Colours.palette.m3onSurfaceVariant
        }

        Repeater {
            model: WorldClock.cities

            Row {
                required property var modelData

                width: layout.width
                spacing: Tokens.spacing.medium

                // Sol o luna según la elevación real del sol en esa ciudad.
                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData.day ? "light_mode" : "dark_mode"
                    color: parent.modelData.day ? Colours.palette.m3primary : Colours.palette.m3outlineVariant
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150
                    elide: Text.ElideRight
                    text: parent.modelData.name
                    color: Colours.palette.m3onSurface
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData.time
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.body.builders.large.build()
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${parent.modelData.weekday}  UTC${parent.modelData.offset >= 0 ? "+" : ""}${parent.modelData.offset}`
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }
    }
}
