pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// Visualizador del audio que está sonando.
//
// Los datos salen de Caelestia, que ya trae cava en su plugin C++: el
// CavaProvider alimenta 60 bandas. Hasta ahora sólo se usaba en el fondo de
// escritorio, donde queda tapado por las ventanas.
//
// Las barras se dibujan aquí en vez de con VisualiserBars (el componente C++
// del plugin). Ese está pensado para el fondo, a lo ancho de la pantalla; con
// el ancho de barra que sale en una barra pequeña no llega a emitir nada
// visible, aun recibiendo valores correctos. Dibujarlas a mano también permite
// agrupar las 60 bandas en menos barras, que es lo que se distingue a este
// tamaño.
//
// Como Cpu y Memory, el proveedor sólo muestrea mientras algo lo referencia:
// sin el ServiceRef los valores se quedan a cero y no se mueve nada.
Item {
    id: root

    readonly property int barCount: 22
    readonly property real barWidth: 4
    readonly property real barSpacing: 2

    implicitWidth: barCount * barWidth + (barCount - 1) * barSpacing
    implicitHeight: Tokens.sizes.bar.innerWidth - Tokens.padding.extraSmall

    // Las 60 bandas de cava agrupadas en barCount barras, quedándose con el
    // pico de cada grupo para que no se pierdan los golpes.
    readonly property var levels: {
        const src = Audio.cava.values;
        const out = [];
        if (!src || src.length === 0) {
            for (let i = 0; i < root.barCount; i++)
                out.push(0);
            return out;
        }
        const step = src.length / root.barCount;
        for (let i = 0; i < root.barCount; i++) {
            let max = 0;
            const end = Math.min(Math.floor((i + 1) * step), src.length);
            for (let j = Math.floor(i * step); j < end; j++)
                if (src[j] > max)
                    max = src[j];
            out.push(max);
        }
        return out;
    }

    // En silencio se oculta, para no dejar una línea muerta ocupando sitio.
    readonly property real peak: {
        let max = 0;
        for (const v of root.levels)
            if (v > max)
                max = v;
        return max;
    }

    opacity: peak > 0.01 ? 1 : 0

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    ServiceRef {
        service: Audio.cava
    }

    Row {
        anchors.centerIn: parent

        spacing: root.barSpacing

        Repeater {
            model: root.barCount

            Rectangle {
                id: bar

                required property int index

                readonly property real level: Math.min(1, root.levels[index] ?? 0)

                width: root.barWidth
                height: Math.max(root.barWidth, root.height * level)
                anchors.verticalCenter: parent.verticalCenter
                radius: width / 2
                color: Colours.palette.m3primary

                Behavior on height {
                    Anim {
                        duration: Tokens.anim.durations.small
                    }
                }
            }
        }
    }
}
