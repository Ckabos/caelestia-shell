# Configuración de usuario

Copia de referencia de lo que vive en `~/.config/caelestia/`. No la lee el
shell desde aquí: está versionada para no perderla y para poder reconstruir el
equipo. Si cambias algo en `~/.config/caelestia/`, acuérdate de traerlo.

| Archivo | Qué controla |
|---|---|
| `shell.json` | Entradas de la barra, iconos de estado, interruptores, fuentes, paso de brillo, idioma |
| `shell-tokens.json` | Tokens internos. Aquí sólo el alto de la barra (`sizes.bar.innerWidth`) |
| `pinned-clipboard.json` | La bóveda del portapapeles. Vive en `~/.local/share/caelestia/`, no en la caché: la versión de OkPanel se guardaba en `~/.cache/ags/` y se perdió sin dejar rastro |

Para restaurarlas:

```sh
cp config/shell.json config/shell-tokens.json ~/.config/caelestia/
```
