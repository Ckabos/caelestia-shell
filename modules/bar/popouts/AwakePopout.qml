import QtQuick.Layouts
import Caelestia.Config
import Caelestia.State
import qs.components
import qs.services

// Desde cuándo está retenida la pantalla y cómo soltarla.
ColumnLayout {
    spacing: Tokens.spacing.small

    StyledText {
        text: "Pantalla retenida"
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        visible: RuntimeState.inhibitingIdleSince > 0
        text: {
            const mins = Math.floor((Date.now() - RuntimeState.inhibitingIdleSince) / 60000);
            if (mins >= 60)
                return `Desde hace ${Math.floor(mins / 60)} h ${mins % 60} min`;
            return `Desde hace ${mins} min`;
        }
    }

    StyledText {
        text: "No se bloqueará ni se apagará"
    }

    StyledText {
        text: "Un clic la suelta  ·  Mod+Shift+C alterna"
        color: Colours.palette.m3outlineVariant
    }
}
