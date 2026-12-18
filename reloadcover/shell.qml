pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Cortina que tapa el parpadeo mientras el panel se reinicia.
//
// Adaptada de reload-cover (Ryoku). Allí la orquestaba su supervisor con
// variables de entorno; aquí la fase se lee de un archivo que escribe
// caelestia-reload, que es lo que hay en este sistema.
//
// Cierra como un diafragma, aguanta mientras el shell arranca y vuelve a
// abrirse. La fase vive en $XDG_RUNTIME_DIR y se vigila con FileView.
ShellRoot {
    id: root

    readonly property string phaseFile: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/caelestia/reload-cover/phase`

    // closing -> hold -> opening -> done
    property string phase: "closing"

    // Red de seguridad: si quien la levantó muere o se descoordina, la cortina
    // se abre sola. Dejar la pantalla tapada es mucho peor que un parpadeo.
    Timer {
        running: root.phase !== "done"
        interval: 10000
        onTriggered: root.phase = "opening"
    }

    FileView {
        path: root.phaseFile
        watchChanges: true
        printErrors: false

        onLoaded: {
            const p = text().trim();
            if (p.length > 0)
                root.phase = p;
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: cover

            required property var modelData

            screen: modelData
            color: "transparent"

            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0
            WlrLayershell.namespace: "caelestia-reload-cover"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true

            // Sin región de entrada: la cortina no debe tragarse los clics,
            // sólo tapar. Si algo va mal, el escritorio sigue usable debajo.
            mask: Region {}

            readonly property real diagonal: Math.sqrt(width * width + height * height)

            // Radio del agujero: la diagonal lo deja destapado, 0 lo cubre.
            readonly property real objetivo: root.phase === "opening" || root.phase === "done" ? diagonal : 0

            // Arranca destapado y el binding se engancha un tick después, para
            // que el primer cambio a 0 pase por el Behavior y se vea cerrar.
            // Enlazándolo de entrada, QML evalúa 0 al construir y la cortina
            // aparecería ya cerrada, de golpe.
            //
            // PanelWindow no es un Item y no admite `states`; de ahí que esto
            // vaya con un binding y no con State/PropertyChanges.
            property real iris: diagonal

            Component.onCompleted: Qt.callLater(() => {
                cover.iris = Qt.binding(() => cover.objetivo);
            })

            Behavior on iris {
                NumberAnimation {
                    duration: 520
                    easing.type: Easing.InOutCubic
                    onFinished: {
                        if (root.phase === "opening")
                            root.phase = "done";
                    }
                }
            }

            // Un rectángulo negro con un agujero circular: se rellena con la
            // regla par-impar, así el círculo recorta en vez de pintar.
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                visible: root.phase !== "done"

                ShapePath {
                    fillColor: "#11111b"
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill

                    PathRectangle {
                        x: 0
                        y: 0
                        width: cover.width
                        height: cover.height
                    }

                    PathSvg {
                        path: {
                            const r = Math.max(0.001, cover.iris);
                            const x = cover.width / 2 - r;
                            const y = cover.height / 2;
                            return `M ${x} ${y} A ${r} ${r} 0 1 0 ${x + r * 2} ${y} A ${r} ${r} 0 1 0 ${x} ${y} Z`;
                        }
                    }
                }
            }

            // El aviso se ata al propio iris y no a root.phase: dentro del
            // delegate de Variants la referencia al ShellRoot no se resolvía y
            // el texto no llegaba a dibujarse nunca.
            Text {
                anchors.centerIn: parent

                text: "Recargando…"
                color: "#c2c1ff"
                font.pixelSize: 20

                // Visible sólo con la cortina ya casi cerrada, para que no
                // aparezca durante el barrido del diafragma.
                opacity: cover.iris < cover.diagonal * 0.15 ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
            }
        }
    }

    // Terminada la apertura ya no pinta nada: el proceso se va solo para no
    // dejar una capa de overlay viva sobre el escritorio.
    onPhaseChanged: {
        if (phase === "done")
            salir.start();
    }

    Timer {
        id: salir

        interval: 150
        onTriggered: Qt.quit()
    }
}
