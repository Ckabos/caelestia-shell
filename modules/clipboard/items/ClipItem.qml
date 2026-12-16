pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.services

Item {
    id: root

    required property var modelData   // { id, preview, isImage }

    signal activated
    signal pinRequested
    signal deleteRequested

    readonly property string cacheDir: `${Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache"}/caelestia/cliphist`
    property string thumbPath

    // Las filas con imagen son más altas que las de texto: una miniatura del
    // tamaño de una línea no deja reconocer la captura, que es para lo que
    // sirve. Las de texto se quedan compactas para que quepan más.
    readonly property int imageRowHeight: Tokens.sizes.launcher.itemHeight * 2.2

    implicitHeight: root.modelData?.isImage ? imageRowHeight : Tokens.sizes.launcher.itemHeight

    // Se decodifica una sola vez por id: si el archivo ya está, no se vuelve a
    // llamar a cliphist.
    onModelDataChanged: {
        thumbPath = "";
        const d = root.modelData;
        if (!d || !d.isImage)
            return;

        // Los fijadores traen su archivo ya en disco: se usa tal cual, sin
        // pasar por cliphist, que además ya no tiene esa entrada si rotó.
        if (d.path) {
            thumbPath = String(d.path);
            return;
        }

        if (!d.id)
            return;
        const out = `${cacheDir}/${d.id}`;
        decodeProc.exec(["sh", "-c", `mkdir -p "$1" && [ -s "$1/$2" ] || cliphist decode "$2" > "$1/$2"`, "_", cacheDir, String(d.id)]);
        thumbPath = out;
    }

    Process {
        id: decodeProc
    }

    anchors.left: parent?.left
    anchors.right: parent?.right

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.activated()
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.margins: Tokens.padding.small

        // Para una imagen se decodifica a un archivo en caché y se enseña la
        // miniatura; para texto basta el icono. La caché se indexa por el id de
        // cliphist, así que abrir el panel otra vez no vuelve a decodificar.
        Item {
            id: kindIcon

            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: root.modelData?.isImage ? height * 1.7 : icon.implicitWidth
            implicitHeight: parent.height - Tokens.padding.extraSmall * 2

            MaterialIcon {
                id: icon

                anchors.centerIn: parent
                visible: !root.modelData?.isImage || thumb.status !== Image.Ready
                text: root.modelData?.isImage ? "image" : "content_paste"
            }

            ClippingRectangle {
                anchors.fill: parent
                visible: thumb.status === Image.Ready
                radius: Tokens.rounding.small
                color: "transparent"

                Image {
                    id: thumb

                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    // Acorde al alto real de la fila: con 64 px la miniatura
                    // grande salía borrosa.
                    sourceSize.height: 160
                    source: root.modelData?.isImage && root.thumbPath ? `file://${root.thumbPath}` : ""
                }
            }
        }

        StyledText {
            id: preview

            anchors.left: kindIcon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: actions.left
            anchors.rightMargin: Tokens.spacing.small
            anchors.verticalCenter: parent.verticalCenter

            // La preview ya viene cortada por el servicio; elide es solo para
            // que no desborde la fila.
            text: root.modelData?.preview ?? ""
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Row {
            id: actions

            spacing: Tokens.spacing.small
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            MaterialIcon {
                text: "push_pin"
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.pinRequested()
                }
            }

            MaterialIcon {
                text: "delete"
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.deleteRequested()
                }
            }
        }
    }
}
