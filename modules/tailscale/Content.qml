pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Panel de Tailscale: estado, esta máquina y el resto del tailnet.
//
// Adaptado de omarchy.tailscale. Se conservan sus atajos de teclado sobre la
// fila seleccionada (c copia la IP, n el nombre, d el DNS) porque son lo que
// hace útil al panel: entras, copias y sales sin tocar el ratón.
StyledRect {
    id: root

    required property ScreenState screenState

    property int cursor: 0

    readonly property string stateLabel: {
        if (Tailscale.needsLogin && !Tailscale.running)
            return "Sin sesión iniciada";
        switch (Tailscale.backendState) {
        case "Running":
            return "Conectado";
        case "Stopped":
            return "Detenido";
        case "NeedsLogin":
            return "Sin sesión iniciada";
        case "NoState":
            return "Sin arrancar";
        default:
            return Tailscale.backendState;
        }
    }

    function selected(): var {
        return Tailscale.peers[cursor] ?? null;
    }

    implicitWidth: 560
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: {
        Tailscale.refresh();
        Qt.callLater(() => keys.forceActiveFocus());
    }

    Item {
        id: keys

        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            const n = Tailscale.peers.length;
            if (event.key === Qt.Key_J || event.key === Qt.Key_Down) {
                if (n > 0)
                    root.cursor = (root.cursor + 1) % n;
            } else if (event.key === Qt.Key_K || event.key === Qt.Key_Up) {
                if (n > 0)
                    root.cursor = (root.cursor - 1 + n) % n;
            } else if (event.key === Qt.Key_C) {
                Tailscale.copy(root.selected()?.ip ?? "");
            } else if (event.key === Qt.Key_N) {
                Tailscale.copy(root.selected()?.name ?? "");
            } else if (event.key === Qt.Key_D) {
                Tailscale.copy(root.selected()?.dns ?? "");
            } else if (event.key === Qt.Key_T) {
                Tailscale.toggle();
            } else if (event.key === Qt.Key_R) {
                Tailscale.refresh();
            } else if (event.key === Qt.Key_Escape) {
                root.screenState.tailscale = false;
            } else {
                return;
            }
            event.accepted = true;
        }
    }

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        Row {
            width: parent.width
            spacing: Tokens.spacing.medium

            StyledText {
                text: "Tailscale"
                color: Colours.palette.m3onSurface
                font: Tokens.font.body.builders.large.build()
            }

            StyledRect {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: stateText.implicitWidth + Tokens.padding.large * 2
                implicitHeight: stateText.implicitHeight + Tokens.padding.extraSmall * 2
                radius: Tokens.rounding.full
                color: Tailscale.running ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

                StyledText {
                    id: stateText

                    anchors.centerIn: parent
                    text: root.stateLabel
                    color: Tailscale.running ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Tailscale.toggle()
                }
            }
        }

        StyledText {
            visible: Tailscale.selfIp !== "" || Tailscale.selfName !== ""
            text: `Esta máquina: ${Tailscale.selfName}${Tailscale.selfIp ? "  ·  " + Tailscale.selfIp : ""}`
            color: Colours.palette.m3onSurfaceVariant
        }

        StyledText {
            visible: Tailscale.lastError !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            text: Tailscale.lastError
            color: Colours.palette.m3error
        }

        StyledText {
            visible: Tailscale.peers.length === 0
            text: Tailscale.needsLogin ? "Inicia sesión con: tailscale up" : "Sin máquinas en el tailnet"
            color: Colours.palette.m3onSurfaceVariant
        }

        StyledText {
            visible: Tailscale.peers.length > 0
            text: `${Tailscale.onlinePeers} de ${Tailscale.peers.length} conectadas  ·  j/k mover · c IP · n nombre · d DNS · t encender · r refrescar`
            color: Colours.palette.m3onSurfaceVariant
        }

        Repeater {
            model: Tailscale.peers

            StyledRect {
                id: peerRow

                required property var modelData
                required property int index

                width: layout.width
                implicitHeight: peerName.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.small
                color: index === root.cursor ? Colours.palette.m3surfaceContainerHigh : "transparent"

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    // Punto de estado: verde conectada, apagado si no.
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: 4
                        color: peerRow.modelData.online ? Colours.palette.m3primary : Colours.palette.m3outlineVariant
                    }

                    StyledText {
                        id: peerName

                        width: 170
                        elide: Text.ElideRight
                        text: peerRow.modelData.name
                        color: Colours.palette.m3onSurface
                    }

                    StyledText {
                        text: peerRow.modelData.ip
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        text: peerRow.modelData.os
                        color: Colours.palette.m3outlineVariant
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.cursor = peerRow.index;
                        Tailscale.copy(peerRow.modelData.ip);
                    }
                }
            }
        }
    }
}
