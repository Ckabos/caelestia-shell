pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Grabación en curso: punto rojo parpadeante y tiempo transcurrido.
//
// Esto no es decoración. Grabando con datos de cliente en pantalla, saber que
// sigue grabando importa, así que es lo único de la barra que parpadea.
Item {
    id: root

    required property ScreenState screenState

    readonly property string elapsedText: {
        const e = Recorder.elapsed;
        const h = Math.floor(e / 3600);
        const m = Math.floor((e % 3600) / 60);
        const s = Math.floor(e % 60).toString().padStart(2, "0");
        if (h > 0)
            return `${h}:${m.toString().padStart(2, "0")}:${s}`;
        return `${m}:${s}`;
    }

    visible: Recorder.running
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        Rectangle {
            id: dot

            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 10
            radius: 5
            color: Colours.palette.m3error

            // En pausa deja de parpadear y se queda a media luz: así se
            // distingue de un vistazo que está detenida, no grabando.
            opacity: Recorder.paused ? 0.4 : 1

            SequentialAnimation on opacity {
                running: Recorder.running && !Recorder.paused
                loops: Animation.Infinite

                NumberAnimation {
                    to: 0.25
                    duration: 700
                }
                NumberAnimation {
                    to: 1
                    duration: 700
                }
            }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: Recorder.paused ? `${root.elapsedText} ⏸` : root.elapsedText
            color: Colours.palette.m3error
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.utilities = !root.screenState.utilities
    }
}
