# Funciones propias del fork

Referencia de todo lo que este fork añade sobre
[caelestia-dots/shell](https://github.com/caelestia-dots/shell). El README es el
de upstream y no recoge nada de esto; el porqué del fork y cómo rebasarlo están
en [PORTING.md](PORTING.md).

Este repo **es** la configuración: `~/.config/quickshell/caelestia` es un
symlink a `~/caelestia-shell`.

## Atajos

Se definen en `~/.config/hypr/conf/keybinds.lua`, fuera de este repo. Los
paneles se abren por IPC
(`qs -c caelestia ipc call drawers toggle <nombre>`), así que funcionan también
desde terminal si el atajo falla.

| Atajo | Qué hace |
|---|---|
| `Mod+V` | Portapapeles: historial, bóveda de fijados, búsqueda, miniaturas de imagen |
| `Mod+.` | Buscador de emojis |
| `Mod+R` | Generador de reverse shells |
| `Mod+Shift+R` | Recordatorios |
| `Mod+Shift+A` | Uso de Claude Code |
| `Mod+Shift+T` | Tailscale |
| `Mod+Shift+W` | Reloj mundial |
| `Mod+Shift+S` | Test de velocidad de red |
| `Mod+Shift+D` | Test de velocidad de disco |
| `Mod+Shift+Q` | QR de la wifi actual |
| `Mod+Shift+C` | Inhibir la suspensión (café) |
| `Mod+Shift+P` | Fijar nota al escritorio |
| `Mod+Shift+Alt+P` | Quitar todas las notas fijadas |
| `Mod+Shift+X` | Anotar sobre la pantalla |
| `Mod+N` | Barra lateral |
| `Mod+Shift+N` | No molestar |
| `Mod+A` / `Mod+C` | Panel principal |
| `Mod+D` / `Mod+Escape` | Lanzador |
| `Impr Pant` | Utilidades (grabadora incluida) |
| `Mod+Impr Pant` | Captura de región |
| `Mod+Ctrl+Impr Pant` | Captura de pantalla completa |
| `Mod+Shift+Impr Pant` | OCR de una región |

## Barra

Horizontal, a diferencia de la vertical de upstream, y en dos piezas.

**Arriba** — el orden sale de `bar.entries` en `shell.json`:

`logo`, `workspaces`, espaciador, `activeWindow`, espaciador, `weather`,
`sysUsage`, `agentUsage`, `linkStatus`, `pentest`, `awake`, `recording`,
`notifCount`, `tray`, `clock`, `power`.

**Abajo** — fija en `modules/drawers/ContentWindow.qml`, no configurable:
visualizador de audio anclado a la izquierda, y centrados la reproducción en
curso y los iconos de estado (wifi, bluetooth, auriculares, audio, micrófono,
batería).

El visualizador va **fuera** del `RowLayout` a propósito: dentro del flujo
ocupa sitio a la izquierda y los dos espaciadores dejan de repartir por igual,
con lo que el grupo central queda descentrado.

### Widgets propios

| Componente | Qué muestra |
|---|---|
| `AudioViz` | Espectro en rombos de contorno que saltan, se desvanecen y se realzan en el golpe del bombo |
| `SysUsage` | CPU y RAM |
| `AgentUsage` | Consumo de Claude Code |
| `LinkStatus` | IP, VPN y Tailscale |
| `WeatherChip` | Temperatura y estado del cielo |
| `NowPlaying` | Pista en curso |
| `NotifCount` | Notificaciones sin leer y No molestar |
| `RecordingChip` | Grabación de pantalla activa |
| `AwakeStatus` | Suspensión inhibida, con el tiempo que queda |
| `PentestStatus` | Target del engagement, IPs por interfaz y listeners |

Casi todos abren su propio panel al pasar el ratón. El visualizador reutiliza
el panel de audio de upstream en vez de duplicarlo.

## Paneles

`clipboard`, `emojis`, `revshells`, `reminders`, `agents`, `tailscale`,
`worldclock`, `speedtest`, `diskSpeedtest`, `wifiqr`, `dropbox`.

Viven en `modules/<nombre>/` con el par `Wrapper.qml` + `Content.qml`, se
registran en `modules/drawers/ContentWindow.qml` y necesitan su región en
`modules/drawers/Regions.qml` o los clics los atraviesan.

Aparte de los paneles hay dos superficies propias: `pins/` (notas fijadas al
escritorio) y `annotate/` (dibujar sobre la pantalla), cada una con su
`shell.qml` y lanzada por script.

## Servicios

`Cliphist`, `RevShells`, `Pentest`, `Agents`, `Reminders`, `Tailscale`,
`WorldClock`, `Dropbox`.

## Scripts

Se instalan en `~/.local/bin` con `setup.sh`:

`caelestia-agent-usage`, `caelestia-annotate`, `caelestia-awake`,
`caelestia-disk-speedtest`, `caelestia-dropbox-status`,
`caelestia-network-password`, `caelestia-network-qr`,
`caelestia-network-speedtest`, `caelestia-network-status`, `caelestia-pin`,
`caelestia-reminder`, `caelestia-worldclock`.

En `scripts/` hay además tres herramientas de desarrollo que no se instalan:
`trs.fish` y `trs-check.py` para las traducciones, y `qml-lint-conventions.py`.

## Idioma

Interfaz y ajustes en español (`general.language: "es"`). Las traducciones son
gettext: `.po` en `po/`, compilados a `.mo` dentro de los recursos Qt. Al tocar
textos hay que regenerarlas:

```sh
scripts/trs.fish raw      # extrae las cadenas
scripts/trs.fish es       # actualiza el .po español
scripts/trs.fish compile  # compila a .mo
```

Un idioma nuevo hay que darlo de alta en `po_files`, dentro de
`plugin/src/Caelestia/I18n/CMakeLists.txt`.

## Configuración

En `config/` hay copia versionada de lo que vive en `~/.config/caelestia/`;
el shell **no** la lee desde aquí. Ver [config/README.md](config/README.md).

## Parches fuera del repo

Dos arreglos en Astal que no viven aquí pero sin los cuales el panel falla:

- **UTF-8**: títulos de ventana que no son UTF-8 válido (WPS Office) colgaban el
  shell.
- **BSSID**: puntos de acceso sin BSSID (redes densas) lo hacían caer.

Si se reinstala Astal desde cero, hay que volver a aplicarlos.
