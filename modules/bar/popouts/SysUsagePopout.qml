import QtQuick.Layouts
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// Detalle de CPU, memoria y disco. Los ServiceRef son obligatorios: estos
// servicios del plugin sólo sondean mientras algo los referencia.
ColumnLayout {
    spacing: Tokens.spacing.small

    ServiceRef {
        service: Cpu
    }

    ServiceRef {
        service: Memory
    }

    ServiceRef {
        service: Storage
    }

    StyledText {
        text: Cpu.name
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        text: `CPU  ${Math.round(Cpu.percentage)} %${Cpu.temperature > 0 ? `  ·  ${Math.round(Cpu.temperature)} °C` : ""}`
    }

    StyledText {
        text: Memory.total > 0 ? `Memoria  ${Math.round(Memory.used / Memory.total * 100)} %` : "Memoria  —"
    }

    StyledText {
        text: `Disco  ${Math.round(Storage.percentage)} %`
    }
}
