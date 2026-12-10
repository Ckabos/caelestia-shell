import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Resumen de uso de Claude Code. El detalle completo está en su panel.
ColumnLayout {
    id: root

    function compact(n: real): string {
        if (n >= 1e9)
            return (n / 1e9).toFixed(1) + " B";
        if (n >= 1e6)
            return (n / 1e6).toFixed(1) + " M";
        if (n >= 1e3)
            return (n / 1e3).toFixed(1) + " k";
        return String(Math.round(n));
    }

    spacing: Tokens.spacing.small

    StyledText {
        text: "Claude Code"
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        text: `Hoy  ${Agents.todayMessages} mensajes  ·  ${root.compact(Agents.todayTokens)} tokens`
    }

    StyledText {
        text: `${Agents.windowDays} días  ${Agents.totalMessages} mensajes  ·  ${Agents.sessions} sesiones`
    }

    StyledText {
        visible: Agents.models.length > 0
        text: Agents.models.length > 0 ? `Más usado: ${Agents.models[0].model}` : ""
        color: Colours.palette.m3onSurfaceVariant
    }
}
