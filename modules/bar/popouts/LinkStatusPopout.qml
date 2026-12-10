import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Por dónde sale el tráfico: VPN y Tailscale.
ColumnLayout {
    spacing: Tokens.spacing.small

    StyledText {
        text: "Túneles"
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        text: {
            if (VPN.connecting)
                return "VPN  conectando…";
            if (VPN.connected)
                return `VPN  ${VPN.selectedProvider || "conectada"}`;
            return "VPN  desconectada";
        }
    }

    StyledText {
        text: Tailscale.running ? `Tailscale  ${Tailscale.onlinePeers} de ${Tailscale.peers.length} máquinas` : "Tailscale  detenido"
    }

    StyledText {
        visible: Tailscale.running && Tailscale.selfIp !== ""
        text: `Esta máquina  ${Tailscale.selfIp}`
        color: Colours.palette.m3onSurfaceVariant
    }
}
