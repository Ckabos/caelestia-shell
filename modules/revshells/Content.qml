pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services

StyledRect {
    id: root

    required property ScreenState screenState

    readonly property int maxShown: 8

    implicitWidth: 700
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.normal

        // LHOST/LPORT detectados, editables: en un engagement a veces hace
        // falta forzar otra IP (p.ej. la del redirector en vez de la local).
        Row {
            spacing: Tokens.spacing.normal
            width: parent.width

            StyledText {
                text: "LHOST"
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledTextField {
                id: lhostField

                text: RevShells.lhost
                onTextChanged: RevShells.lhost = text
                implicitWidth: 180
            }

            StyledText {
                text: "LPORT"
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledTextField {
                id: lportField

                text: RevShells.lport
                onTextChanged: RevShells.lport = text
                implicitWidth: 90
            }

            StyledRect {
                radius: Tokens.rounding.normal
                color: Colours.palette.m3secondaryContainer
                implicitWidth: redetect.implicitWidth + Tokens.padding.normal * 2
                implicitHeight: redetect.implicitHeight + Tokens.padding.small * 2

                StyledText {
                    id: redetect

                    anchors.centerIn: parent
                    text: "Redetectar"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: RevShells.detect()
                }
            }
        }

        StyledTextField {
            id: search

            placeholderText: "Buscar payload…"
            text: RevShells.query
            onTextChanged: RevShells.query = text
            width: parent.width
        }

        ShellList {
            width: parent.width
            implicitHeight: Math.min(root.maxShown, count) * (Tokens.sizes.launcher.itemHeight + Tokens.spacing.small)
        }
    }
}
