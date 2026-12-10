import QtQuick

// Botón mínimo de la botonera de una nota. No usa los componentes de Caelestia
// a propósito: esto corre como shell aparte y no carga su sistema de diseño.
Rectangle {
    id: root

    property string label
    signal triggered

    implicitWidth: text.implicitWidth + 14
    implicitHeight: text.implicitHeight + 8
    radius: height / 2
    color: area.containsMouse ? "#4a4a57" : "#2b2b35"
    border.width: 1
    border.color: "#55555f"

    Text {
        id: text

        anchors.centerIn: parent
        text: root.label
        color: "#e6e6ee"
        font.pixelSize: 12
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.triggered()
    }
}
