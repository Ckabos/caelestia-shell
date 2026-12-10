pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.modules.bar.popouts // Need to import this module so the Wrapper type is the same as others

Item {
    id: root

    required property ShellScreen screen
    required property real borderThickness

    readonly property alias content: content
    // Abierto cuando hay un popout activo o cuando está desacoplado. Antes se
    // miraba "y > 0", que servía como señal de desacople mientras los popouts
    // nacían siempre en y=0; los de la barra de abajo se anclan al borde
    // inferior, así que su y siempre es > 0 y nunca llegaban a cerrarse: su
    // fondo se quedaba pintado en pantalla.
    property real offsetScale: content.isDetached || content.hasCurrent ? 0 : 1

    visible: width > 0 && height > 0
    clip: true

    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight * (1 - offsetScale)

    // Barra horizontal: los popouts cuelgan debajo de ella, así que
    // currentCenter es una coordenada X (ver Bar.qml) y el popout se desplaza
    // a lo largo de la barra, no a lo alto de la pantalla.
    y: {
        if (content.isDetached)
            return (parent.height - content.nonAnimHeight) / 2;
        // Desde la barra de abajo el popout tiene que subir, no bajar: pegado
        // al borde inferior del área de paneles, que ya excluye esa barra.
        if (content.edge === "bottom")
            return parent.height - implicitHeight;
        return 0;
    }
    x: {
        if (content.isDetached)
            return (parent.width - content.nonAnimWidth) / 2;

        const off = content.currentCenter - borderThickness - content.nonAnimWidth / 2;
        const diff = parent.width - Math.floor(off + content.nonAnimWidth);
        if (diff < 0)
            return off + diff;
        return Math.max(off, 0);
    }

    Behavior on offsetScale {
        Anim {}
    }

    Behavior on y {
        Anim {
            duration: content.animLength
            easing: content.animCurve
        }
    }

    Behavior on x {
        enabled: root.offsetScale < 1

        Anim {
            duration: content.animLength
            easing: content.animCurve
        }
    }

    Wrapper {
        id: content

        screen: root.screen
        offsetScale: root.offsetScale

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: content.edge === "bottom" ? undefined : parent.top
        anchors.bottom: content.edge === "bottom" ? parent.bottom : undefined
        anchors.topMargin: (-implicitHeight - 5) * root.offsetScale
        anchors.bottomMargin: (-implicitHeight - 5) * root.offsetScale
    }
}
