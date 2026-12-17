pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// Panel de reconocimiento: mientras escucha muestra un espectro en vivo del
// audio que está analizando, y al acertar lo sustituye por la canción.
//
// El espectro sale de cava, igual que el visualizador de la barra, así que lo
// que se mueve es exactamente el audio que se le está mandando a songrec, no
// una animación de adorno.
StyledRect {
    id: root

    required property ScreenState screenState

    readonly property bool escuchando: SongRec.state === "listening"
    readonly property int barras: 28

    implicitWidth: 460
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    // Sin el ServiceRef cava no muestrea y las barras se quedan planas.
    ServiceRef {
        service: Audio.cava
    }

    // Al encontrarla se deja ver un momento y el panel se cierra solo: ya está
    // en el portapapeles y mantenerlo abierto no aporta nada.
    Timer {
        running: SongRec.state === "found" || SongRec.state === "failed"
        interval: SongRec.state === "found" ? 6000 : 2500
        onTriggered: root.screenState.songrec = false
    }

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.large

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: {
                if (SongRec.state === "listening")
                    return "Escuchando…";
                if (SongRec.state === "found")
                    return SongRec.title;
                if (SongRec.state === "failed")
                    return "No se reconoció la canción";
                return "Reconocer música";
            }
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
            elide: Text.ElideRight
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: SongRec.state === "found" && SongRec.artist.length > 0
            text: `${SongRec.artist}  ·  copiado al portapapeles`
            color: Colours.palette.m3onSurfaceVariant
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }

        // Espectro en vivo. Las barras crecen desde el centro hacia arriba y
        // hacia abajo, como el indicador de Shazam.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter

            implicitWidth: parent.width
            implicitHeight: 90
            opacity: root.escuchando ? 1 : 0.25

            Behavior on opacity {
                Anim {}
            }

            Row {
                anchors.centerIn: parent

                spacing: 4

                Repeater {
                    model: root.barras

                    Rectangle {
                        id: barra

                        required property int index

                        // Las bandas de cava repartidas entre las barras del
                        // panel, quedándose con el pico de cada grupo.
                        readonly property real nivel: {
                            if (!root.escuchando)
                                return 0.04;
                            const src = Audio.cava.values;
                            if (!src || src.length === 0)
                                return 0.04;
                            const paso = src.length / root.barras;
                            let max = 0;
                            const fin = Math.min(Math.floor((barra.index + 1) * paso), src.length);
                            for (let i = Math.floor(barra.index * paso); i < fin; i++)
                                if (src[i] > max)
                                    max = src[i];
                            return Math.max(0.04, Math.min(1, max));
                        }

                        width: 6
                        height: Math.max(6, 86 * nivel)
                        radius: width / 2
                        anchors.verticalCenter: parent.verticalCenter

                        color: {
                            const a = Colours.palette.m3primary;
                            const b = Colours.palette.m3tertiary;
                            const t = root.barras > 1 ? barra.index / (root.barras - 1) : 0;
                            return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
                        }

                        Behavior on height {
                            Anim {
                                duration: Tokens.anim.durations.small
                            }
                        }
                    }
                }
            }
        }
    }
}
