pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Components
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// Visualizador del audio que está sonando.
//
// No se porta nada de Ryoku: Caelestia ya trae esto de serie, con cava en su
// plugin C++ (CavaProvider alimenta y VisualiserBars dibuja). Hasta ahora sólo
// se usaba en el fondo de escritorio, donde queda tapado por las ventanas.
//
// Como Cpu y Memory, el proveedor sólo muestrea mientras algo lo referencia:
// sin el ServiceRef los valores se quedan a cero y no se mueve nada.
Item {
    id: root

    // 60 barras (lo que marca services.visualiserBars) no caben en 120 px: a
    // 2 px de separación cada una se quedaría sin ancho. Con 180 y 1 px de
    // separación salen a 2 px, que ya se distinguen.
    implicitWidth: 180
    implicitHeight: Tokens.sizes.bar.innerWidth - Tokens.padding.extraSmall

    // En silencio se oculta, para no dejar una línea muerta ocupando sitio.
    // No se usa `settled` del dibujante: informa false incluso con todos los
    // valores a cero. Se mira el pico real de los datos.
    readonly property real peak: {
        let max = 0;
        for (const v of Audio.cava.values)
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

    VisualiserBars {
        id: bars

        anchors.fill: parent

        values: Audio.cava.values
        primaryColor: Colours.palette.m3primary
        secondaryColor: Colours.palette.m3inversePrimary
        rounding: Tokens.rounding.extraSmall
        spacing: 1
        animationDuration: Tokens.anim.durations.small
    }
}
