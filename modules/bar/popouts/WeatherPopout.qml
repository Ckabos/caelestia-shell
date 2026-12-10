import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Condición actual y máximas del día. El pronóstico completo está en el
// dashboard, a un clic.
ColumnLayout {
    spacing: Tokens.spacing.small

    StyledText {
        visible: Weather.city !== ""
        text: Weather.city
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        text: `${Weather.temp}  ·  ${Weather.description}`
    }

    StyledText {
        visible: !!Weather.cc
        text: Weather.cc ? `Sensación ${Math.round(Weather.cc.feelsLikeC ?? 0)} °C` : ""
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        visible: Weather.forecast.length > 0
        text: {
            const d = Weather.forecast[0];
            if (!d)
                return "";
            return `Hoy  máx ${Math.round(d.maxTempC ?? 0)} °  ·  mín ${Math.round(d.minTempC ?? 0)} °`;
        }
        color: Colours.palette.m3onSurfaceVariant
    }
}
