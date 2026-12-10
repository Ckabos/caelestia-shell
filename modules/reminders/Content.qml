pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services

// Flujo de recordatorios, adaptado del plugin omarchy.reminders de Ryoku.
//
// Se conserva su idea: dos pasos (primero los minutos, luego el mensaje) en un
// único campo, todo por teclado. Lo que cambia es la piel: el original usaba
// el sistema de diseño de Ryoku (Style.*, Color.*, BorderSurface) y aquí va
// con los componentes y tokens de Caelestia. También se añade la lista de
// pendientes, que el plugin no tenía y sin la cual no hay forma de ver ni
// cancelar un recordatorio sin ir a la terminal.
StyledRect {
    id: root

    required property ScreenState screenState

    property string step: "minutes"
    property string minutes: ""

    readonly property string prompt: step === "minutes" ? "¿En cuántos minutos?" : "¿De qué te aviso?"

    function reset(): void {
        step = "minutes";
        minutes = "";
        field.text = "";
    }

    function submit(): void {
        const value = field.text.trim();

        if (step === "minutes") {
            // Enter en vacío cierra, como en el plugin original.
            if (!value) {
                root.screenState.reminders = false;
                return;
            }
            if (!/^[1-9][0-9]*$/.test(value))
                return;

            root.minutes = value;
            root.step = "message";
            field.text = "";
            field.forceActiveFocus();
            return;
        }

        Reminders.schedule(root.minutes, value);
        root.screenState.reminders = false;
    }

    implicitWidth: 460
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    onVisibleChanged: {
        if (visible) {
            reset();
            Qt.callLater(() => field.forceActiveFocus());
        }
    }

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        StyledText {
            text: root.step === "message" ? `${root.prompt}  ·  en ${root.minutes} min` : root.prompt
            color: Colours.palette.m3onSurfaceVariant
        }

        StyledTextField {
            id: field

            width: parent.width
            placeholderText: root.step === "minutes" ? "15" : "Revisar el escaneo"
            inputMethodHints: root.step === "minutes" ? Qt.ImhDigitsOnly : Qt.ImhNone
            validate: root.step === "minutes" ? /^[1-9][0-9]*$/ : undefined

            onAccepted: root.submit()
            Keys.onEscapePressed: {
                if (text)
                    text = "";
                else
                    root.screenState.reminders = false;
            }
        }

        StyledText {
            visible: Reminders.count > 0
            text: Reminders.count === 1 ? "1 pendiente" : `${Reminders.count} pendientes`
            color: Colours.palette.m3onSurfaceVariant
        }

        Repeater {
            model: Reminders.pending

            StyledText {
                required property var modelData

                width: layout.width
                elide: Text.ElideRight
                color: Colours.palette.m3onSurface
                text: {
                    const mins = Math.max(1, Math.round((modelData?.remainingSeconds ?? 0) / 60));
                    return `· ${modelData?.label ?? ""} — en ${mins} min`;
                }
            }
        }

        StyledRect {
            visible: Reminders.count > 0
            implicitWidth: cancelText.implicitWidth + Tokens.padding.large * 2
            implicitHeight: cancelText.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh

            StyledText {
                id: cancelText

                anchors.centerIn: parent
                text: "Cancelar todos"
                color: Colours.palette.m3onSurface
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Reminders.clearAll()
            }
        }
    }
}
