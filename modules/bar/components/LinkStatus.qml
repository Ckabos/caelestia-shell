pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// VPN y Tailscale: los dos responden a la misma pregunta —¿por dónde sale mi
// tráfico?—, así que comparten sitio en la barra.
//
// Cada uno sólo aparece cuando está activo. Trabajando con clientes, saber de
// un vistazo si el túnel sigue en pie importa más que el adorno.
Item {
    id: root

    required property ScreenState screenState

    readonly property bool anyUp: VPN.connected || VPN.connecting || Tailscale.running

    visible: anyUp
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        // VPN
        Row {
            spacing: Tokens.spacing.extraSmall
            visible: VPN.connected || VPN.connecting

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: VPN.connecting ? "sync" : "vpn_lock"
                color: VPN.connecting ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: VPN.connecting ? "…" : (VPN.selectedProvider || "VPN")
                color: VPN.connecting ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3primary
            }
        }

        // Tailscale: se muestra el número de máquinas conectadas, que es el
        // dato que de verdad dice si el tailnet está vivo.
        Row {
            spacing: Tokens.spacing.extraSmall
            visible: Tailscale.running

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: "device_hub"
                color: Colours.palette.m3secondary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: `${Tailscale.onlinePeers}`
                color: Colours.palette.m3secondary
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.tailscale = !root.screenState.tailscale
    }
}
