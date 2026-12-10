# Port de OkPanel → Caelestia

Fork de [caelestia-dots/shell](https://github.com/caelestia-dots/shell) con los
widgets propios que OkPanel tenía y Caelestia no trae.

## Por qué un fork y no un plugin

Caelestia anuncia un sistema de plugins (repos `caelestia-dots/plugins` y
`example-plugin`) pero **ambos están vacíos** — solo contienen un `LICENSE`. El
`plugin/` dentro del shell es C++ interno (compresión de texturas), no una API
para widgets de usuario.

Como el shell se instala clonando el repo en `$XDG_CONFIG_HOME/quickshell/caelestia`,
el repo **es** la configuración: personalizarlo significa forkearlo.

## Mantenerse al día con upstream

```sh
git fetch upstream
git rebase upstream/main     # o merge, según prefieras resolver conflictos
```

`upstream` tiene el push deshabilitado a propósito (`git remote -v` lo muestra
como `DISABLED`) para no empujar nada al repo original por accidente.

## Estado actual

Fork desplegado en `~/.config/quickshell/caelestia` (es donde Quickshell busca
la config). El mismo contenido vive en `~/caelestia-shell` para trabajar en git.

### Hecho

| | |
|---|---|
| `services/Cliphist.qml` | historial + bóveda de fijadores + encoders + búsqueda |
| `services/RevShells.qml` | los 50 payloads + autodetección de LHOST/LPORT |
| `services/Pentest.qml` | IPs por interfaz, listeners, target del engagement |

Son los Singletons de datos: toda la lógica, lista para que la UI se enganche a
sus propiedades. Los tres pasan `qmllint` y su lógica shell está probada contra
el sistema real (IPs, LHOST/LPORT y un listener de prueba con `nc`).

### Pendiente

1. **Instalar dependencias y compilar** — `./setup.sh` (necesita sudo).
   Falta `libqalculate`: sin ella el plugin C++ no compila y el shell no
   arranca (`module "Caelestia.Config" is not installed`). También
   `ddcutil`, `aubio` y `fish`.
2. **UI de cada módulo** — los servicios ya exponen todo lo necesario:
   `Cliphist.filteredEntries`, `Cliphist.pinned`, `RevShells.filtered`,
   `Pentest.ips`, `Pentest.listeners`, `Pentest.target`.
3. **Emojis** — sin empezar. No hay nada reutilizable en QML.

### Probar sin romper nada

```sh
qs -c caelestia      # primer plano; Ctrl+C y todo vuelve como estaba
```

OkPanel sigue corriendo aparte y no se pisan. El autoarranque solo se cambia
cuando decidas migrar de verdad (ver final de `setup.sh`).

## Qué hay que portar

Lo que Caelestia **ya cubre** y no se toca: workspaces, reloj, batería,
bluetooth, audio, red, tray, notificaciones, OSD, lock, dashboard, launcher.

Lo que **falta** y es el objetivo de este fork:

| Módulo | Líneas (TS) | Prioridad | Notas |
|---|---:|---|---|
| `clipboardManager` | 877 | **alta** | Bóveda de payloads + historial + encoders B64/URL |
| `reverseShells` | 403 | **alta** | Generador estilo revshells.com |
| `emojiManager` | 218 | media | Picker con búsqueda |
| `IpWidget` | 111 | media | IPs por interfaz (eth/wifi/vpn) en la barra |
| `PortMonitor` | 104 | media | Puertos a la escucha |
| `TargetTracker` | 61 | baja | Target del engagement actual |
| `VpnIndicator` | 15 | baja | Indicador de VPN activa |

Total: ~1.790 líneas de TypeScript/GTK a reescribir en QML/Qt.

## Referencias útiles (no partir de cero)

Implementaciones de cliphist en QML que sirven de base — todas usan el mismo
backend (`cliphist`) que ya se usaba en OkPanel:

- [`AxOS-project/Sleex`](https://github.com/AxOS-project/Sleex) →
  `src/share/sleex/services/Cliphist.qml` — Singleton con búsqueda fuzzy,
  detección de imágenes y pegado vía `ydotool`. La más completa de las vistas.
- [`Nurysso/Hecate`](https://github.com/Nurysso/Hecate) → `config/quickshell/services/Cliphist.qml`
- [`tacit-os/tacit`](https://github.com/tacit-os/tacit) → `services/Cliphist.qml`
- [`amanhex/Ukishima`](https://github.com/amanhex/Ukishima) → `Singletons/Cliphist.qml`
- [`end-4/dots-hyprland`](https://github.com/end-4/dots-hyprland) — el repo de
  dotfiles con Quickshell más grande (16.8k ★), buena cantera de patrones.

Para emojis no se encontró nada reutilizable en QML; lo que hay
(`omarchy-emoji-picker`, `omarchy-emojis-nerd`) es para Omarchy, no Quickshell.
Para reverse shells / target tracker / port monitor no existe nada: son propios.

## Dónde va cada cosa

```
modules/<nombre>/        componentes de UI (el patrón de upstream)
modules/bar/components/  lo que se dibuja en la barra
services/<Nombre>.qml    Singletons de datos (como Cliphist.qml)
```

La configuración de usuario (opciones, no código) va aparte, en
`~/.config/caelestia/shell.json`, y admite overrides por monitor en
`~/.config/caelestia/monitors/<monitor>/shell.json`.

## Lecciones que traemos de OkPanel

Bugs reales que costaron tiempo allá y conviene no repetir aquí:

1. **Truncar siempre la vista previa del portapapeles.** Una sola entrada de
   1,8 MB (un script de 25.000 líneas) metía el main loop al 100% de CPU y
   dejaba la barra sin dibujarse. Cortar a ~2000 caracteres, y hacerlo en el
   pipe (`head -c`) para que el texto grande ni siquiera llegue al shell.
2. **Nada de estado que dependa del ciclo de vida de un widget de lista.** Los
   reconciliadores desparentan y recrean hijos; los timers de limpieza deben
   vivir en el componente padre.
3. **Identificar monitores por EDID, no por nombre de puerto.** `DP-2`/`HDMI-A-1`
   cambian según el orden de detección del kernel.
