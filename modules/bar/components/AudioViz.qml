pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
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
// No se usa VisualiserBars (el componente C++ del plugin): está pensado para el
// fondo, a lo ancho de la pantalla, y con el ancho de barra que sale en una
// barra pequeña no llega a emitir nada visible, aun recibiendo valores buenos.
//
// El espectro se dibuja como un solo polígono: la silueta por arriba y su
// espejo por abajo. Además de ser lo que se pidió, sale mucho más barato que un
// rectángulo por banda, que costaba ~20 puntos de CPU con la música sonando.
//
// Como Cpu y Memory, el proveedor sólo muestrea mientras algo lo referencia:
// sin el ServiceRef los valores se quedan a cero y no se mueve nada.
Item {
    id: root

    // Menos puntos que bandas a propósito: con los 60 los picos salen tan
    // juntos que el zigzag se lee como una cinta en vez de como ángulos.
    readonly property int points: 15

    // Referencia móvil para aprovechar todo el alto. Medido en marcha, cava se
    // queda muy por debajo de 1 salvo en los golpes (con el volumen a 0.28, el
    // máximo de todas las bandas rondaba 0.34), así que a escala cruda el
    // trazo usaba menos de la mitad de los 26 px. Sube de golpe con el pico y
    // baja despacio, como el automático de cualquier visualizador.
    property real reference: 0.35

    readonly property real floorRef: 0.12

    onPeakChanged: {
        if (peak > reference)
            reference = peak;
        else
            reference = Math.max(floorRef, reference * 0.96);
    }

    // Escala lineal sobre esa referencia. Una curva que levante los niveles
    // bajos sube los valles hacia la zona media y aplana el zigzag.
    function shape(v: real): real {
        return Math.min(1, Math.max(0, v) / Math.max(root.floorRef, root.reference));
    }

    implicitWidth: 358
    implicitHeight: Tokens.sizes.bar.innerWidth - Tokens.padding.extraSmall

    // Las bandas de cava repartidas en `points`, quedándose con el pico de cada
    // grupo para que no se pierdan los golpes.
    readonly property var levels: {
        const src = Audio.cava.values;
        const out = [];
        if (!src || src.length === 0) {
            for (let i = 0; i < root.points; i++)
                out.push(0);
            return out;
        }
        const step = src.length / root.points;
        for (let i = 0; i < root.points; i++) {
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

    Shape {
        id: shape

        anchors.fill: parent

        // La silueta de ida por arriba y la de vuelta por abajo, cerrando el
        // polígono. En silencio queda una línea fina en el centro en vez de
        // colapsar a nada.
        readonly property var outline: {
            const lv = root.levels;
            const n = root.points;
            const cy = height / 2;
            const minHalf = 0.75;
            const maxHalf = Math.max(minHalf, height / 2);
            const step = n > 0 ? width / n : 0;
            const top = [];
            const bottom = [];

            // Cada banda es un diente: se parte de la línea central, se sube al
            // pico en mitad del hueco y se vuelve a bajar. Encadenando puntos
            // sin pasar por el centro las pendientes se funden y el conjunto se
            // lee como una cinta ondulada en vez de como ángulos.
            for (let i = 0; i < n; i++) {
                const half = minHalf + root.shape(lv[i] ?? 0) * (maxHalf - minHalf);
                const peakX = (i + 0.5) * step;

                top.push(Qt.point(i * step, cy - minHalf));
                top.push(Qt.point(peakX, cy - half));
                bottom.push(Qt.point(i * step, cy + minHalf));
                bottom.push(Qt.point(peakX, cy + half));
            }
            top.push(Qt.point(width, cy - minHalf));
            bottom.push(Qt.point(width, cy + minHalf));

            const pts = top.concat(bottom.reverse());
            if (pts.length > 0)
                pts.push(pts[0]);
            return pts;
        }

        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"

            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: shape.width
                y2: 0

                GradientStop {
                    position: 0
                    color: Colours.palette.m3primary
                }
                GradientStop {
                    position: 1
                    color: Colours.palette.m3tertiary
                }
            }

            PathPolyline {
                path: shape.outline
            }
        }
    }
}
