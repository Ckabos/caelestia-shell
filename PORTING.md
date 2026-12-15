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

Este repo **es** la configuración: `~/.config/quickshell/caelestia` es un
symlink a `~/caelestia-shell`. Antes eran dos copias que había que sincronizar
a mano y acabaron divergiendo. No hace falta `build/` para ejecutar: el plugin
C++ se instala en `/usr/lib/qt6/qml/Caelestia` (`setup.sh`).

### Hecho

| | |
|---|---|
| `services/Cliphist.qml` | historial + bóveda de fijadores + encoders + búsqueda |
| `services/RevShells.qml` | los 50 payloads + autodetección de LHOST/LPORT |
| `services/Pentest.qml` | IPs por interfaz, listeners, target del engagement |
| `modules/clipboard/` | UI del portapapeles (historial y bóveda) |
| `modules/revshells/` | drawer del generador de reverse shells |
| `modules/bar/components/PentestStatus.qml` | chips de target, IPs y puertos |
| barra horizontal | barra arriba, dashboard abajo, launcher a la izquierda |

Esta tabla es sólo el arranque del port. El inventario completo y al día está
en [FUNCIONES.md](FUNCIONES.md): once paneles, diez widgets de barra, ocho
servicios, doce scripts y las dos superficies sueltas (notas fijadas y
anotación de pantalla).

Lo de los emojis quedó al revés de lo previsto: se dijo que no haría falta
portarlos porque `caelestia emoji -p` ya lo resolvía, y acabaron haciéndose
como panel propio en `modules/emojis/`, con `Mod+.`.

### Pendiente

1. **Probar el drawer de reverse shells** — registrado y con `Mod+R` ya activo,
   pero nunca ha generado un payload ni se ha comprobado el LHOST que detecta.
2. **Probar la bóveda del portapapeles** — sigue vacía (0 entradas), así que ese
   camino no se ha ejercitado nunca. La de OkPanel vivía en `~/.cache/ags/` y se
   perdió.
3. **Rebase sobre upstream** — el fork toca justo los archivos que upstream
   modifica más (la barra), así que `git rebase upstream/main` va a dar
   conflictos ahí.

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
