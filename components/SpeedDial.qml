pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Caelestia.Config
import qs.services

// Un dial de 270°, con su lectura digital en el centro.
//
// Adaptado de SpeedTestOverlay de Ryoku, que dibujaba el cluster sobre un
// velo casi negro con paleta clara fija. Aquí va sobre la superficie del tema
// y toma los colores de Colours, así que funciona en claro y en oscuro.
Item {
    id: root

    required property string label
    required property real value
    required property real fullScale
    property string unit: "Mbps"
    property bool live: false

    readonly property real fraction: fullScale > 0 ? Math.min(1, Math.max(0, value / fullScale)) : 0

    implicitWidth: 180
    implicitHeight: 180

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Arco de fondo: el recorrido completo.
        ShapePath {
            strokeWidth: 10
            strokeColor: Colours.palette.m3surfaceContainerHighest
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - 14
                radiusY: root.height / 2 - 14
                startAngle: 135
                sweepAngle: 270
            }
        }

        // Arco de valor.
        ShapePath {
            strokeWidth: 10
            strokeColor: root.live ? Colours.palette.m3primary : Colours.palette.m3secondary
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - 14
                radiusY: root.height / 2 - 14
                startAngle: 135
                sweepAngle: 270 * root.fraction

                Behavior on sweepAngle {
                    NumberAnimation {
                        duration: Tokens.anim.durations.large
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.value > 0 ? (root.value < 10 ? root.value.toFixed(1) : Math.round(root.value)) : "—"
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.scale(1.8).build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.unit
            color: Colours.palette.m3onSurfaceVariant
        }
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: root.label
        color: root.live ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
    }
}
