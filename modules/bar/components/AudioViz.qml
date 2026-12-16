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
// No se usa VisualiserBars (el componente C++ del plugin): está pensado para el
// fondo, a lo ancho de la pantalla, y con el ancho de barra que sale en una
// barra pequeña no llega a emitir nada visible, aun recibiendo valores buenos.
//
// Cada banda es un rombo suelto dibujado sólo con su contorno: un cuadrado
// girado 45° al que se le quita el relleno. Crece, salta y se desvanece con su
// nivel, de forma que en los valles casi no se ve y los golpes destacan.
//
// Como Cpu y Memory, el proveedor sólo muestrea mientras algo lo referencia:
// sin el ServiceRef los valores se quedan a cero y no se mueve nada.
Item {
    id: root

    // 24 rombos ocupan 567 px. El grupo de reproducción empieza sobre los 756,
    // así que queda hueco de sobra; pasando de ~30 sí se juntarían.
    readonly property int points: 24

    // Lado del cuadrado antes de girarlo; al girar 45° la diagonal es ese lado
    // por raíz de dos, que es lo que tiene que caber en el alto.
    readonly property real cell: 15
    readonly property real gap: 9

    // Cuánto se despega del centro un rombo a tope de nivel.
    readonly property real jump: 3

    // En el golpe los rombos saltan bastante más: es lo que hace que el rebote
    // se vea y no sólo se oiga.
    readonly property real jumpNow: jump * (1 + hit * 0.9)

    implicitWidth: points * cell + (points - 1) * gap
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

    // En silencio se oculta entero, para no dejar una fila muerta ocupando
    // sitio.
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

    // Referencia móvil para aprovechar todo el alto. Medido en marcha, cava se
    // queda muy por debajo de 1 salvo en los golpes (con el volumen a 0.28, el
    // máximo de todas las bandas rondaba 0.34), así que a escala cruda los
    // rombos apenas se moverían. Sube de golpe con el pico y baja despacio,
    // como el automático de cualquier visualizador.
    property real reference: 0.35

    readonly property real floorRef: 0.12

    onPeakChanged: {
        if (peak > reference)
            reference = peak;
        else
            reference = Math.max(floorRef, reference * 0.96);
    }

    function shape(v: real): real {
        return Math.min(1, Math.max(0, v) / Math.max(root.floorRef, root.reference));
    }

    // Pico retenido por banda: sube de golpe y baja despacio, de modo que
    // queda un rombo tenue flotando por encima del sólido marcando hasta dónde
    // llegó el último golpe.
    property var holds: []

    readonly property real holdDecay: 0.055

    // A 20 Hz en vez de con cada muestra de cava: recalcularlo 60 veces por
    // segundo repinta los 15 rombos de pico y costaba el doble de CPU, para una
    // marca que de por sí baja despacio.
    Timer {
        running: root.peak > 0.01
        repeat: true
        interval: 50
        onTriggered: {
            const prev = root.holds.length === root.points ? root.holds : new Array(root.points).fill(0);
            const next = [];
            for (let i = 0; i < root.points; i++) {
                const level = root.shape(root.levels[i] ?? 0);
                next.push(level > prev[i] ? level : Math.max(0, prev[i] - root.holdDecay));
            }
            root.holds = next;
        }
    }

    // Energía del bombo: el primer cuarto de bandas, que es donde cae. El
    // latido por tempo marca el compás pero no distingue un golpe fuerte de uno
    // flojo, así que el rebote hay que sacarlo de aquí.
    readonly property real bass: {
        const n = Math.max(1, Math.floor(root.points * 0.25));
        let sum = 0;
        for (let i = 0; i < n; i++)
            sum += root.levels[i] ?? 0;
        return sum / n;
    }

    // Media móvil contra la que se compara: un golpe es destacar sobre lo que
    // venía sonando, no pasar de un umbral fijo. Con un umbral fijo, la música
    // fuerte lo dispara siempre y la suave no lo dispara nunca.
    property real bassAvg: 0.1

    // 1 justo al golpear, cae a 0 enseguida.
    property real hit: 0

    // Momento del último golpe, para no encadenarlos. Medido a 171 bpm, con
    // umbral 1.3 y sin descanso salía a 7,4 golpes por segundo contra los 2,9
    // del tempo: el realce no llegaba a bajar nunca y, estando siempre puesto,
    // dejaba de notarse.
    property real lastHit: 0

    onBassChanged: {
        const now = Date.now();
        if (bass > bassAvg * 1.25 && bass > 0.1 && now - lastHit > 170) {
            lastHit = now;
            punch.restart();
        }

        // Media lenta: si persigue al grave de cerca, cualquier subida queda
        // enseguida por debajo del umbral y el golpe se pierde.
        bassAvg = bassAvg * 0.94 + bass * 0.06;
    }

    NumberAnimation {
        id: punch

        target: root
        property: "hit"
        from: 1
        to: 0
        duration: 300
        easing.type: Easing.OutCubic
    }

    // Latido con el tempo, no con el volumen: en los pasajes suaves las bandas
    // apenas se mueven y el conjunto se queda quieto. El bpm lo calcula el
    // propio plugin.
    property real beat: 1

    // Lo que de verdad se nota en el rebote es el golpe, así que pesa mucho más
    // que el latido de fondo.
    scale: beat + hit * 0.12
    transformOrigin: Item.Center

    // El compás lo marca un temporizador y el pulso es una animación suelta que
    // se relanza en cada golpe. En bucle con `loops: Infinite` daba un pulso y
    // se quedaba parado: basta con que el bpm parpadee a 0 un instante para que
    // el ciclo se corte y ya no vuelva a arrancar solo.
    Timer {
        running: Audio.beatTracker.bpm > 0 && root.peak > 0.01
        repeat: true
        interval: Math.max(200, Math.min(1500, 60000 / Math.max(1, Audio.beatTracker.bpm)))
        onTriggered: pulse.restart()
    }

    NumberAnimation {
        id: pulse

        target: root
        property: "beat"
        from: 1.05
        to: 1
        duration: 220
        easing.type: Easing.OutCubic
    }


    ServiceRef {
        service: Audio.cava
    }

    ServiceRef {
        service: Audio.beatTracker
    }


    // Segmentos sueltos entre rombo y rombo. Van de la punta derecha de uno a
    // la punta izquierda del siguiente, así que la línea sólo ocupa el hueco y
    // no cruza por dentro, como hacía el trazo continuo. Siguen el salto de
    // cada extremo, de modo que se inclinan con ellos.
    Item {
        id: chain

        anchors.fill: parent
        z: -1

        // Media diagonal del rombo: el cuadrado se gira 45°, así que su punta
        // queda a la mitad de la diagonal, que es el lado por raíz de dos.
        function reach(level: real): real {
            return root.cell * (0.3 + 0.7 * level) * Math.SQRT1_2;
        }

        function centre(i: int): real {
            return i * (root.cell + root.gap) + root.cell / 2;
        }

        Repeater {
            model: root.points - 1

            Rectangle {
                id: link

                required property int index

                readonly property real fromLevel: root.shape(root.levels[link.index] ?? 0)
                readonly property real toLevel: root.shape(root.levels[link.index + 1] ?? 0)

                readonly property real x1: chain.centre(link.index) + chain.reach(link.fromLevel)
                readonly property real y1: chain.height / 2 - link.fromLevel * root.jumpNow
                readonly property real x2: chain.centre(link.index + 1) - chain.reach(link.toLevel)
                readonly property real y2: chain.height / 2 - link.toLevel * root.jumpNow

                x: link.x1
                y: link.y1 - height / 2
                width: Math.max(0, Math.hypot(link.x2 - link.x1, link.y2 - link.y1))
                height: 1

                transformOrigin: Item.TopLeft
                rotation: Math.atan2(link.y2 - link.y1, link.x2 - link.x1) * 180 / Math.PI

                color: Qt.alpha(Colours.palette.m3primary, 0.35)
                antialiasing: false
            }
        }
    }

    Row {
        anchors.centerIn: parent

        spacing: root.gap

        Repeater {
            model: root.points

            // Celda de ancho fijo: si el rombo marcase el ancho, al crecer y
            // encoger movería a los demás y la fila entera bailaría de lado.
            Item {
                id: cell

                required property int index

                readonly property real level: root.shape(root.levels[cell.index] ?? 0)
                readonly property real hold: root.holds[cell.index] ?? 0

                implicitWidth: root.cell
                implicitHeight: root.height

                // Marca del último pico: mismo rombo, más grande y muy tenue.
                // Va detrás para que no tape al sólido.
                Rectangle {
                    anchors.centerIn: parent

                    width: root.cell * (0.3 + 0.7 * cell.hold)
                    height: width
                    rotation: 45
                    visible: cell.hold > cell.level + 0.04

                    color: "transparent"
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3tertiary, 0.35)

                    transform: Translate {
                        y: -cell.hold * root.jumpNow
                    }
                }

                // Un cuadrado girado 45° sin relleno: el rombo queda dibujado
                // sólo con la línea del borde.
                Rectangle {
                    anchors.centerIn: parent

                    width: root.cell * (0.3 + 0.7 * cell.level)
                    height: width
                    rotation: 45

                    color: "transparent"

                    // En el golpe la línea engorda: con un trazo de 1 px el
                    // rebote se perdía, porque sólo cambiaba el tamaño.
                    border.width: 1 + root.hit * 1.2
                    border.color: {
                        const a = Colours.palette.m3primary;
                        const b = Colours.palette.m3tertiary;
                        const t = root.points > 1 ? cell.index / (root.points - 1) : 0;
                        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
                    }

                    // Se desvanece con su propio nivel: en los valles queda
                    // casi invisible y sólo los golpes se leen. El golpe sube
                    // además el suelo, de modo que los apagados también asoman.
                    opacity: Math.min(1, 0.1 + 0.9 * cell.level + root.hit * 0.35)

                    transform: Translate {
                        y: -cell.level * root.jumpNow
                    }
                }
            }
        }
    }
}
