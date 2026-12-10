pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Estado de Tailscale y lista de máquinas del tailnet.
//
// Adaptado del plugin omarchy.tailscale de Ryoku. Se porta el núcleo —estado,
// máquinas y encender/apagar—; se dejan fuera los nodos de salida de Mullvad,
// el cambio de cuenta y Taildrop, que en el original dependen de la capa de
// cuentas de Omarchy.
//
// Caelestia ya trae un interruptor de VPN que conoce Tailscale; lo que añade
// esto es la lista de máquinas con sus IPs, que el interruptor no da.
Singleton {
    id: root

    property string backendState: "Unknown"
    property string selfName: ""
    property string selfDnsName: ""
    property string selfIp: ""
    property bool needsLogin: false
    property string lastError: ""
    readonly property list<var> peers: []

    readonly property bool running: backendState === "Running"
    readonly property int onlinePeers: {
        let n = 0;
        for (const p of peers)
            if (p.online)
                n++;
        return n;
    }

    function refresh(): void {
        if (!statusProc.running)
            statusProc.running = true;
    }

    function toggle(): void {
        root.lastError = "";
        ctlProc.exec(["tailscale", running ? "down" : "up"]);
        refreshTimer.restart();
    }

    function copy(value: string): void {
        if (value)
            copyProc.exec(["wl-copy", "--", value]);
    }

    Process {
        id: copyProc
    }

    Process {
        id: ctlProc

        stderr: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t)
                    root.lastError = t;
            }
        }
    }

    Process {
        id: statusProc

        // --json no falla cuando está parado: devuelve BackendState y poco más,
        // que es justo lo que hace falta para pintar ese estado.
        command: ["tailscale", "status", "--json"]

        stdout: StdioCollector {
            onStreamFinished: {
                let d = {};
                try {
                    d = JSON.parse(text);
                } catch (e) {
                    root.backendState = "Unknown";
                    return;
                }

                root.backendState = d.BackendState ?? "Unknown";
                root.needsLogin = !!d.AuthURL;

                const self = d.Self ?? {};
                root.selfName = self.HostName ?? "";
                root.selfDnsName = (self.DNSName ?? "").replace(/\.$/, "");
                root.selfIp = (self.TailscaleIPs ?? [])[0] ?? "";

                const out = [];
                const peerMap = d.Peer ?? {};
                for (const key in peerMap) {
                    const p = peerMap[key];
                    out.push({
                        name: p.HostName ?? "",
                        dns: (p.DNSName ?? "").replace(/\.$/, ""),
                        ip: (p.TailscaleIPs ?? [])[0] ?? "",
                        online: !!p.Online,
                        os: p.OS ?? ""
                    });
                }
                // Primero las conectadas, luego por nombre.
                out.sort((a, b) => (b.online - a.online) || a.name.localeCompare(b.name));
                root.peers = out;
            }
        }
    }

    Timer {
        id: refreshTimer

        interval: 1200
        onTriggered: root.refresh()
    }

    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
