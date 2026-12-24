# Funciones propias del fork

Referencia de todo lo que este fork añade sobre
[caelestia-dots/shell](https://github.com/caelestia-dots/shell). El README es el
de upstream y no recoge nada de esto; el porqué del fork y cómo rebasarlo están
en [PORTING.md](PORTING.md).

Este repo **es** la configuración: `~/.config/quickshell/caelestia` es un
symlink a `~/caelestia-shell`.

## Atajos

Se definen en `~/.config/hypr/conf/keybinds.lua`, fuera de este repo. Los
paneles se abren por IPC (`qs -c caelestia ipc call drawers toggle <nombre>`),
así que funcionan también desde terminal si el atajo falla.

`Mod+,` abre la hoja con todos los atajos del sistema, no sólo estos.

| Atajo | Qué hace |
|---|---|
| `Mod+,` | **Hoja de atajos**: los 105 del sistema, agrupados por secciones |
| `Mod+V` | Portapapeles: historial, bóveda de fijados, búsqueda, miniaturas |
| `Mod+.` | Buscador de emojis |
| `Mod+W` | Selector de fondos (carrusel centrado abajo) |
| `Mod+G` | Grabar la pantalla; púlsalo otra vez para parar |
| `Mod+Impr Pant` | **Ryoshot**: capturar, anotar, censurar, OCR, exportar |
| `Mod+Shift+M` | Reconocer la canción que suena, con espectro en vivo |
| `Mod+R` | Generador de reverse shells |
| `Mod+Shift+R` | Recordatorios |
| `Mod+Shift+A` | Uso de Claude Code |
| `Mod+Shift+T` | Tailscale |
| `Mod+Shift+W` | Reloj mundial |
| `Mod+Shift+S` | Test de velocidad de red |
| `Mod+Shift+D` | Test de velocidad de disco |
| `Mod+Shift+Q` | QR de la wifi actual |
| `Mod+Shift+C` | Inhibir la suspensión (café) |
| `Mod+Shift+P` | Fijar una nota al escritorio |
| `Mod+Shift+Alt+P` | Quitar todas las notas fijadas |
| `Mod+N` | Barra lateral |
| `Mod+Shift+N` | No molestar |
| `Mod+A` / `Mod+C` | Panel principal |
| `Mod+D` / `Mod+Escape` | Lanzador de aplicaciones |
| `Impr Pant` | Utilidades |
| `Mod+Shift+Impr Pant` | OCR de una región |

Comentados porque ryoshot los cubre: `Mod+Shift+X` (editor de anotaciones) y
`Mod+Ctrl+Print` (captura de pantalla completa). Los scripts siguen instalados.

## Barra

Horizontal, a diferencia de la vertical de upstream, y en dos piezas.

**Arriba** — el orden sale de `bar.entries` en `shell.json`: `logo`,
`workspaces`, espaciador, `activeWindow`, espaciador, `weather`, `sysUsage`,
`agentUsage`, `linkStatus`, `pentest`, `awake`, `recording`, `notifCount`,
`tray`, `clock`, `power`.

Los escritorios se numeran con kanji (一 … 十). Requiere `displayType: "Text"` y
las etiquetas globales vacías, porque tienen prioridad sobre el número.

**Abajo** — fija en `modules/drawers/ContentWindow.qml`: el visualizador de
audio anclado a la izquierda, y centrados la reproducción y los iconos de
estado.

El visualizador va **fuera** del `RowLayout` a propósito: dentro del flujo
ocupa sitio a la izquierda y los dos espaciadores dejan de repartir por igual,
con lo que el grupo central queda descentrado.

### Widgets propios

| Componente | Qué muestra |
|---|---|
| `AudioViz` | Espectro en rombos de contorno unidos por segmentos; saltan, se desvanecen y se realzan en el golpe del bombo |
| `SysUsage` | CPU y RAM |
| `AgentUsage` | Consumo de Claude Code |
| `LinkStatus` | IP, VPN y Tailscale |
| `WeatherChip` | Temperatura y estado del cielo |
| `NowPlaying` | Pista en curso |
| `NotifCount` | Notificaciones sin leer y No molestar |
| `RecordingChip` | Grabación de pantalla activa |
| `AwakeStatus` | Suspensión inhibida, con el tiempo que queda |
| `PentestStatus` | Target del engagement, IPs por interfaz y listeners |

Casi todos abren su panel al pasar el ratón. El visualizador reutiliza el panel
de audio de upstream en vez de duplicarlo; como vive fuera del `RowLayout`, su
detección se hace en `BarWrapper` y no en la barra.

## Paneles

`clipboard`, `emojis`, `revshells`, `reminders`, `agents`, `tailscale`,
`worldclock`, `speedtest`, `diskSpeedtest`, `wifiqr`, `dropbox`, `keybinds`,
`songrec`.

Viven en `modules/<nombre>/` con el par `Wrapper.qml` + `Content.qml`, se
registran en `modules/drawers/Panels.qml`, declaran su estado en
`components/ScreenState.qml` y necesitan su región en
`modules/drawers/Regions.qml` o los clics los atraviesan.

Aparte hay tres superficies que corren como shell propio, cada una con su
`shell.qml`: `pins/` (notas fijadas, de ryopin), `annotate/` (dibujar sobre la
pantalla) y `ryoshot/`.

### Ryoshot

Editor de capturas portado de Ryoku, en `Mod+Impr Pant`. Selección de región,
pantalla o ventana con redimensionado y retardo, anotaciones, censura, modo
*Beautify* con fondos y formatos para redes, y exportación a disco,
portapapeles, OCR, búsqueda por imagen y envío al móvil por KDE Connect.

Invoca binarios propios de Ryoku que aquí no existen, resueltos con wrappers
para poder volver a bajarlo de upstream sin rehacer parches: `ryoku-cmd-grim`,
`ryoku-cmd-ocr`, `ryoku-cmd-google-lens`, `ryoku-shell` y `ryoku-hub`.

**La búsqueda por imagen sube la captura a un alojamiento externo** (0x0.st)
porque Lens no acepta archivos locales. No usarla con material de cliente.

## El color sigue al fondo de pantalla

Con el esquema `dynamic`, Caelestia deriva su paleta del fondo y la deja en
`~/.local/state/caelestia/scheme.json`. El resto del entorno no se enteraba, así
que el daemon `HyprTheme` vigila ese archivo y encadena dos generadores:

- **`caelestia-hypr-theme`** escribe `~/.config/hypr/conf/theme.lua` y recarga
  Hyprland. El borde de las ventanas activas es un degradado de nueve paradas
  con un núcleo de luz concentrado — un cometa — que `borderangle` hace girar
  cada tres segundos. Va en blanco y negro, `060606` con el núcleo en blanco
  puro: 20,3 a 1 de contraste. **Es lo único del entorno que no sigue al fondo
  de pantalla**, y es deliberado: el marco se lleva casi toda la superficie del
  borde, así que teñirlo dejaba el borde entero del color del fondo en vez de
  leerse negro. El negro no es absoluto porque un `000000` se confunde con la
  sombra del borde y con los huecos entre ventanas.
- **`caelestia-term-colours`** escribe `~/.cache/wal/colors-kitty.conf`, la ruta
  que kitty ya incluía desde la época de pywal, y recarga las terminales
  abiertas con SIGUSR1.

**La terminal se mantiene siempre oscura**, aunque el fondo de pantalla pase el
esquema a modo claro: se le toma el matiz, no la luminosidad. Sus ANSI se
invierten antes de usarlos, porque en un esquema claro vienen en escala
invertida; la escala acromática se impone en rampa, porque el esquema la da
desordenada y las aplicaciones que usan `color8` para texto atenuado lo
resaltaban más que el normal; y el contraste se mide contra la mezcla con el
fondo de pantalla, no contra el color escrito, porque la ventana es
translúcida. Con opacidad 0.5 sobre un fondo claro ningún color alcanza el
mínimo legible, ni el blanco puro, así que `background_opacity` la fija el
generador y sube sólo cuando hace falta.

La rotación automática del fondo se enciende desde la píldora del panel de
`Mod+W`: clic para alternar, clic derecho para doblar el intervalo, rueda para
ajustarlo de quince en quince minutos. El estado vive en
`~/.local/state/caelestia/wallpaper-auto.json` y el temporizador en el daemon
`WallpaperRotate`, no en el singleton `WallpaperAuto`: los singletons de QML
sólo se instancian cuando algo los referencia, así que allí el temporizador no
llegaba a arrancar hasta abrir el lanzador.

## Servicios

`Cliphist`, `RevShells`, `Pentest`, `Agents`, `Reminders`, `Tailscale`,
`WorldClock`, `Dropbox`, `Keybinds`, `SongRec`, `LauncherPrefill`,
`WallpaperAuto`.

`LauncherPrefill` es el puente para abrir el lanzador con una búsqueda ya
escrita; es lo que permite que `Mod+W` vaya directo al selector de fondos, que
no es un panel propio sino un modo del lanzador.

## Scripts

Se instalan en `~/.local/bin` con `setup.sh`:

`caelestia-agent-usage`, `caelestia-annotate`, `caelestia-awake`,
`caelestia-disk-speedtest`, `caelestia-dropbox-status`, `caelestia-keybinds`,
`caelestia-network-password`, `caelestia-network-qr`,
`caelestia-network-speedtest`, `caelestia-network-status`, `caelestia-pin`,
`caelestia-reminder`, `caelestia-ryoshot`, `caelestia-songrec`,
`caelestia-worldclock`, `caelestia-hypr-theme`, `caelestia-term-colours`,
`caelestia-reload`, más los cinco puentes `ryoku-*` de ryoshot.

En `scripts/` hay además herramientas que no se instalan: `trs.fish` y
`trs-check.py` para las traducciones, y `qml-lint-conventions.py`.

## El hook que salva el panel tras actualizar

El plugin C++ se compila a mano, así que pacman no lo reconstruye cuando cambia
el soname de algo contra lo que enlaza. Pasó de verdad: sndio fue de `.so.7` a
`.so.9`, eso dejó colgada a `libcava-git`, al reconstruirla su soname pasó de
`.so.0` a `.so.1`, y el panel dejó de arrancar.

`scripts/caelestia-plugin.hook` se instala en `/etc/pacman.d/hooks/` y lanza
`caelestia-rebuild-plugin` tras actualizar libcava, cava, aubio, sndio, qt6,
quickshell, m3shapes o pipewire. Sólo recompila si encuentra librerías sin
resolver, así que no penaliza las actualizaciones normales.

**Actualiza con `yay -Syu`, no con `pacman -Syu`**: pacman sólo ve los repos
oficiales y deja los paquetes del AUR enlazados a librerías que ya no existen.
`checkrebuild`, de `rebuild-detector`, lista lo que quedó roto.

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

`shell-tokens.json` lleva los ajustes de tamaño: alto de la barra
(`sizes.bar.innerWidth`) y tamaño de las miniaturas de fondos
(`sizes.launcher.wallpaperWidth`), del que depende también el alto del panel.

## Parches fuera del repo

Dos arreglos en Astal que no viven aquí pero sin los cuales el panel falla:

- **UTF-8**: títulos de ventana que no son UTF-8 válido (WPS Office) colgaban el
  shell.
- **BSSID**: puntos de acceso sin BSSID (redes densas) lo hacían caer.

Si se reinstala Astal desde cero, hay que volver a aplicarlos.

## Procedencia

Lo tomado de otros proyectos, con su origen:

- **ryoshot** y **ryopin** (notas fijadas) — de [Ryoku](https://github.com/Ryoku-dev/ryoku)
- **reconocimiento de música** y la idea de la hoja de atajos — de
  [iNiR](https://github.com/snowarch/inir) de snowarch, que a su vez es fork de
  illogical-impulse. La hoja se reescribió entera: la suya depende de
  `ryoku-hub` y la mitad de su interfaz es una tabla periódica.
- Varios paneles (recordatorios, speedtest, QR de wifi, agentes) vienen de
  plugins de omarchy adaptados.
