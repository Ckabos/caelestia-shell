import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import "lib/pinlayout.js" as PinLayout

// Una nota fijada: la imagen con sombra, arrastrable y con zoom a la rueda.
//
// Adaptado de ryopin (Ryoku). Se conservan sus detalles medidos: el hueco
// transparente para que la sombra no la recorte el compositor, el ajuste a un
// tercio del ancho de pantalla, y que las dimensiones de la imagen (no su
// status) sean lo que dispara la colocación, porque Image.status llega a Ready
// un fotograma antes de que sourceSize tenga valores.
//
// Lo de Ryoku que se sustituye: copiar usaba `ryoku-shell clip-copy` y editar
// abría su propio editor; aquí es wl-copy y xdg-open.
PanelWindow {
    id: pin

    property var entry: ({})

    signal closed(string path)

    readonly property int screenW: screen ? screen.width : 0
    readonly property int screenH: screen ? screen.height : 0
    readonly property int natW: shot.sourceSize.width
    readonly property int natH: shot.sourceSize.height
    readonly property bool measured: natW > 0 && natH > 0
    readonly property var fitted: PinLayout.fitSize(natW > 0 ? natW : 1, natH > 0 ? natH : 1, screenW, screenH)

    // fitted siembra el tamaño; la rueda rompe esos enlaces para redimensionar.
    property int frameW: fitted.w
    property int frameH: fitted.h

    // Hueco transparente alrededor para que la sombra tenga dónde caer.
    readonly property int gutter: 28

    property int slotX: 0
    property int slotY: 0
    property bool seeded: false

    function seedSlot(): void {
        const f = PinLayout.fitSize(natW > 0 ? natW : 1, natH > 0 ? natH : 1, screenW, screenH);
        frameW = f.w;
        frameH = f.h;
        const p = PinLayout.slotPosition(entry.index || 0, f, screenW, screenH);
        const c = pin.onScreen(p.x, p.y);
        slotX = c.x;
        slotY = c.y;
        seeded = true;
    }

    function onScreen(x: int, y: int): var {
        return PinLayout.clamp({
            x: x,
            y: y
        }, {
            w: pin.frameW,
            h: pin.frameH
        }, pin.screenW, pin.screenH, pin.gutter);
    }

    function reclamp(): void {
        const c = pin.onScreen(slotX, slotY);
        slotX = c.x;
        slotY = c.y;
    }

    function copyShot(): void {
        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", entry.path]);
    }

    function openShot(): void {
        Quickshell.execDetached(["xdg-open", entry.path]);
    }

    function closeSelf(): void {
        pin.closed(entry.path);
    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "caelestia-pins"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    anchors {
        top: true
        left: true
    }

    implicitWidth: frameW + gutter * 2
    implicitHeight: frameH + gutter * 2
    margins.left: slotX - gutter
    margins.top: slotY - gutter

    onMeasuredChanged: if (measured && !seeded)
        seedSlot()
    Component.onCompleted: if (measured && !seeded)
        seedSlot()

    FocusScope {
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: pin.closeSelf()

        Item {
            id: body

            x: pin.gutter
            y: pin.gutter
            width: pin.frameW
            height: pin.frameH

            HoverHandler {
                id: hoverH
            }

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: "#1b1b22"
                border.width: 1
                border.color: "#44444f"
                clip: true

                Image {
                    id: shot

                    anchors.fill: parent
                    anchors.margins: 1
                    source: pin.entry.path ? `file://${pin.entry.path}` : ""
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: false
                    smooth: true
                }

                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowBlur: 0.6
                    shadowColor: "#cc000000"
                }
            }

            // Arrastrar mueve la nota; la rueda la escala alrededor del centro.
            MouseArea {
                id: dragArea

                property bool dragging: false
                property int startX: 0
                property int startY: 0

                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                cursorShape: dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                onPressed: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        pin.closeSelf();
                        return;
                    }
                    dragging = true;
                    startX = mouse.x;
                    startY = mouse.y;
                }
                onReleased: dragging = false
                onPositionChanged: mouse => {
                    if (!dragging)
                        return;
                    const c = pin.onScreen(pin.slotX + mouse.x - startX, pin.slotY + mouse.y - startY);
                    pin.slotX = c.x;
                    pin.slotY = c.y;
                }
                onDoubleClicked: pin.copyShot()

                onWheel: wheel => {
                    const factor = wheel.angleDelta.y > 0 ? 1.1 : 1 / 1.1;
                    const w = Math.max(48, Math.min(pin.screenW - pin.gutter * 2, Math.round(pin.frameW * factor)));
                    const h = Math.max(48, Math.round(w * (pin.natH / Math.max(1, pin.natW))));
                    pin.frameW = w;
                    pin.frameH = h;
                    pin.reclamp();
                }
            }

            // Botonera, sólo al pasar por encima.
            Row {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 6
                spacing: 6
                visible: hoverH.hovered

                PinButton {
                    label: "copiar"
                    onTriggered: pin.copyShot()
                }

                PinButton {
                    label: "abrir"
                    onTriggered: pin.openShot()
                }

                PinButton {
                    label: "✕"
                    onTriggered: pin.closeSelf()
                }
            }
        }
    }
}
