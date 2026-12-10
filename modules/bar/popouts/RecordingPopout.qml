import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Estado de la grabación. Los controles están en el panel de utilidades, que
// es donde pueden ir con su confirmación; aquí sólo se informa.
ColumnLayout {
    spacing: Tokens.spacing.small

    StyledText {
        text: Recorder.paused ? "Grabación en pausa" : "Grabando"
        color: Recorder.paused ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3error
    }

    StyledText {
        text: {
            const e = Recorder.elapsed;
            const h = Math.floor(e / 3600);
            const m = Math.floor((e % 3600) / 60);
            const s = Math.floor(e % 60).toString().padStart(2, "0");
            return h > 0 ? `${h}:${m.toString().padStart(2, "0")}:${s}` : `${m}:${s}`;
        }
    }

    StyledText {
        text: "Impr Pant abre los controles"
        color: Colours.palette.m3outlineVariant
    }
}
