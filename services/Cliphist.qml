pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Historial del portapapeles (cliphist) + bóveda de fijadores.
//
// La bóveda es lo que diferencia esto de un gestor normal: guarda payloads de
// uso frecuente (webshells, reverse shells, LFI, PTY...) con un alias, fuera
// del historial rotatorio de cliphist, en un JSON propio.
Singleton {
    id: root

    // ── Historial ───────────────────────────────────────────────────────────
    // Cada entrada: { id: string, preview: string, isImage: bool }
    readonly property list<var> entries: []
    property bool loading: false

    // ── Bóveda de fijadores ─────────────────────────────────────────────────
    // Cada fijador: { label: string, content: string }
    readonly property list<var> pinned: []

    // ── Búsqueda ────────────────────────────────────────────────────────────
    property string query: ""

    readonly property list<var> filteredEntries: {
        const q = query.trim().toLowerCase();
        if (q === "")
            return entries;
        return entries.filter(e => e.preview.toLowerCase().includes(q));
    }

    readonly property list<var> filteredPinned: {
        const q = query.trim().toLowerCase();
        if (q === "")
            return pinned;
        return pinned.filter(p => p.label.toLowerCase().includes(q) || p.content.toLowerCase().includes(q));
    }

    // Tope de la vista previa de cada entrada.
    //
    // NO quitar: en OkPanel, una sola entrada grande (un script de 1.8 MB /
    // 25.000 líneas copiado de golpe) metida entera en un label con wrap
    // mandaba el bucle principal al 100% de CPU y dejaba la barra sin
    // dibujarse. Esto es una lista: la entrada se usa copiándola por su id, de
    // modo que aquí sólo hace falta reconocerla de un vistazo.
    readonly property int previewMaxChars: 2000
    readonly property string thumbDir: `${Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache"}/caelestia/cliphist`

    readonly property string pinFile: `${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/caelestia/pinned-clipboard.json`

    // Las imágenes fijadas van a archivo aparte, no dentro del JSON. Meter los
    // bytes como texto los destruye: StdioCollector los decodifica como UTF-8 y
    // cada byte inválido acaba en U+FFFD, de modo que un PNG de 770 KiB se
    // guardaba como 1,4 MB de basura que ya no era una imagen.
    readonly property string pinImageDir: `${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/caelestia/pinned-images`

    signal copied(string what)
    signal failed(string reason)

    function refresh(): void {
        if (listProc.running)
            return;
        root.loading = true;
        listProc.running = true;
    }

    // Copia la entrada al portapapeles por su id (cliphist decode | wl-copy).
    // Nunca se pasa el contenido como argumento: puede ser binario o enorme.
    function copyEntry(id: string): void {
        copyProc.exec(["sh", "-c", `cliphist decode ${id} | wl-copy`]);
        root.copied("entrada");
    }

    function deleteEntry(id: string): void {
        delProc.exec(["sh", "-c", `cliphist list | grep -m1 '^${id}\\s' | cliphist delete`]);
        refreshTimer.restart();
    }

    function wipe(): void {
        delProc.exec(["cliphist", "wipe"]);
        refreshTimer.restart();
    }

    // Encoders: útiles para payloads (base64 para bypass, url para query params).
    function copyEncoded(id: string, kind: string): void {
        const enc = kind === "base64" ? "base64 -w0" : "jq -sRr @uri";
        copyProc.exec(["sh", "-c", `cliphist decode ${id} | ${enc} | wl-copy`]);
        root.copied(kind);
    }

    function copyText(text: string): void {
        copyTextProc.stdinText = text;
        copyTextProc.running = true;
        root.copied("fijador");
    }

    // ── Bóveda ──────────────────────────────────────────────────────────────

    function pinEntry(id: string, label: string, isImage: bool): void {
        // Las imágenes se vuelcan a disco con redirección del shell, sin pasar
        // por la salida del proceso: así los bytes llegan intactos.
        if (isImage) {
            const path = `${root.pinImageDir}/${id}`;
            pinImageProc.pendingLabel = label;
            pinImageProc.pendingPath = path;
            pinImageProc.exec(["sh", "-c", `mkdir -p "$1" && cliphist decode "$2" > "$1/$2"`, "_", root.pinImageDir, String(id)]);
            return;
        }

        // Para texto sí se resuelve el contenido real antes de guardarlo: la
        // preview que muestra cliphist viene truncada y escapada.
        pinResolveProc.pendingLabel = label;
        pinResolveProc.exec(["cliphist", "decode", id]);
    }

    function addPin(label: string, content: string): void {
        const next = pinned.slice();
        next.push({
            label: label,
            content: content
        });
        root.pinned = next;
        savePins();
    }

    function addPinImage(label: string, path: string): void {
        const next = pinned.slice();
        next.push({
            label: label,
            path: path,
            isImage: true
        });
        root.pinned = next;
        savePins();
    }

    // Copia un fijador: si es imagen va desde su archivo, porque el contenido
    // no cabe en el JSON sin romperse.
    function copyPin(entry: var): void {
        if (entry?.isImage && entry?.path) {
            copyProc.exec(["sh", "-c", `wl-copy < "$1"`, "_", String(entry.path)]);
            root.copied("imagen fijada");
            return;
        }
        copyText(entry?.content ?? "");
    }

    function removePin(index: int): void {
        if (index < 0 || index >= pinned.length)
            return;
        const entry = pinned[index];
        const next = pinned.slice();
        next.splice(index, 1);
        root.pinned = next;
        savePins();

        // Su archivo se va con ella: si no, el directorio crece con imágenes
        // que ya no referencia nadie.
        if (entry?.isImage && entry?.path)
            delProc.exec(["rm", "-f", String(entry.path)]);
    }

    function savePins(): void {
        pinFileView.setText(JSON.stringify(root.pinned, null, 2));
    }

    Component.onCompleted: refresh()

    // cliphist list devuelve "<id>\t<preview>". Se corta la preview en el pipe
    // para que el texto grande ni siquiera llegue al shell.
    Process {
        id: pruneProc
    }

    Process {
        id: listProc

        command: ["sh", "-c", `cliphist list | cut -c 1-${root.previewMaxChars}`]

        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                for (const line of text.split("\n")) {
                    if (line.trim() === "")
                        continue;
                    const tab = line.indexOf("\t");
                    if (tab < 0)
                        continue;
                    const id = line.slice(0, tab);
                    const preview = line.slice(tab + 1);
                    // cliphist marca los binarios así:
                    //   [[ binary data 9 KiB png 1984x868 ]]
                    const bin = preview.match(/\[\[\s*binary data\s+(\S+\s*\S*)\s+(png|jpe?g|gif|bmp|webp)\s+(\d+)x(\d+)/i);
                    out.push({
                        id: id,
                        // Para una imagen, el texto crudo no dice nada útil: se
                        // reescribe como "PNG · 1984×868 · 9 KiB".
                        preview: bin ? `${bin[2].toUpperCase()}  ·  ${bin[3]}×${bin[4]}  ·  ${bin[1]}` : preview,
                        isImage: !!bin
                    });
                }
                root.entries = out;
                root.loading = false;

                // Las miniaturas se guardan por id. Al borrar entradas esos
                // archivos quedarían huérfanos y la caché crecería sin fin, así
                // que se barren los que ya no están en la lista.
                const vivos = out.filter(e => e.isImage).map(e => e.id).join(" ");
                pruneProc.exec(["sh", "-c", `d="$1"; shift; [ -d "$d" ] || exit 0; for f in "$d"/*; do [ -e "$f" ] || continue; n=$(basename "$f"); case " $* " in *" $n "*) ;; *) rm -f "$f";; esac; done`, "_", root.thumbDir, ...vivos.split(" ").filter(Boolean)]);
            }
        }

        onExited: code => {
            root.loading = false;
            if (code !== 0)
                root.failed("cliphist list falló");
        }
    }

    Process {
        id: copyProc
    }

    Process {
        id: delProc
    }

    Process {
        id: copyTextProc

        property string stdinText: ""

        command: ["wl-copy"]
        stdinEnabled: true
        onStarted: {
            write(stdinText);
            stdinEnabled = false;
        }
    }

    // Resuelve el contenido completo de una entrada para fijarla.
    Process {
        id: pinResolveProc

        property string pendingLabel: ""

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length > 0)
                    root.addPin(pinResolveProc.pendingLabel, text);
                else
                    root.failed("no se pudo leer la entrada");
            }
        }
    }

    // Vuelca una imagen a su archivo de la bóveda. No lleva StdioCollector a
    // propósito: la redirección la hace el shell, así que los bytes nunca pasan
    // por una cadena de texto.
    Process {
        id: pinImageProc

        property string pendingLabel: ""
        property string pendingPath: ""

        onExited: code => {
            if (code === 0)
                root.addPinImage(pinImageProc.pendingLabel, pinImageProc.pendingPath);
            else
                root.failed("no se pudo guardar la imagen");
        }
    }

    // Debounce: borrar dispara varios cambios seguidos en el db.
    Timer {
        id: refreshTimer

        interval: 150
        onTriggered: root.refresh()
    }

    // El db de cliphist cambia cada vez que se copia algo.
    FileView {
        path: `${Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache"}/cliphist/db`
        watchChanges: true
        onFileChanged: refreshTimer.restart()
    }

    FileView {
        id: pinFileView

        path: root.pinFile
        watchChanges: true
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (Array.isArray(parsed))
                    root.pinned = parsed;
            } catch (e) {
                root.failed("bóveda ilegible, se ignora");
            }
        }
        onLoadFailed: err => {
            // Aún no existe: se crea al fijar el primero.
            root.pinned = [];
        }
    }
}
