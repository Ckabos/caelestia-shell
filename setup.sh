#!/usr/bin/env bash
#
# Instala las dependencias que faltan y compila el shell.
#
#   ./setup.sh            instala deps + compila
#   ./setup.sh --no-deps  solo compila (si ya instalaste las deps)
#
# NO autoarranca nada ni toca tu OkPanel: para probar el shell se lanza a mano
# con `qs -c caelestia`, y así puedes volver atrás cerrando la ventana.

set -euo pipefail

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m [ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m [!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m [x]\033[0m %s\n' "$*"; exit 1; }

SHELL_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia"

[ "${1:-}" = "--no-deps" ] || {
  info "Instalando dependencias que faltan"
  # Lo que ya estaba en el sistema no se reinstala (--needed).
  # libqalculate es obligatoria: sin ella el plugin C++ no compila y el shell
  # ni siquiera arranca (module "Caelestia.Config" is not installed).
  sudo pacman -S --needed --noconfirm \
    libqalculate ddcutil aubio fish \
    || die "falló la instalación de dependencias de repos"

  # Del AUR. qt6-m3shapes-git es OBLIGATORIA: media docena de módulos hacen
  # "import M3Shapes" y sin ella el shell no carga (Type ... unavailable).
  # quickshell-git lo pide el upstream, pero el 'quickshell' de los repos
  # sirve igual; se intenta y si falla no se aborta.
  command -v yay >/dev/null || die "hace falta yay para las dependencias del AUR"
  yay -S --needed --noconfirm qt6-m3shapes-git caelestia-cli \
    || die "falló la instalación de dependencias del AUR"
  yay -S --needed --noconfirm ttf-cascadia-code-nerd ttf-rubik-vf \
    || warn "no se pudieron instalar las fuentes (solo afecta la estética)"
  ok "dependencias listas"
}

[ -d "$SHELL_DIR" ] || die "no existe $SHELL_DIR (¿clonaste el fork ahí?)"

info "Compilando el shell"
cd "$SHELL_DIR"
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/ \
  || die "cmake falló"
cmake --build build || die "la compilación falló"
ok "compilado"

info "Instalando el plugin"
sudo cmake --install build || die "falló la instalación del plugin"
ok "plugin instalado"

# Backends de los módulos propios: se invocan por ruta absoluta desde el QML,
# así que sin esto los paneles abren pero no hacen nada.
info "Instalando scripts auxiliares"
mkdir -p "$HOME/.local/bin"
for s in caelestia-reminder caelestia-network-speedtest caelestia-disk-speedtest caelestia-network-status caelestia-network-qr caelestia-network-password caelestia-agent-usage caelestia-dropbox-status caelestia-worldclock caelestia-pin caelestia-annotate caelestia-awake caelestia-ryoshot caelestia-songrec caelestia-keybinds caelestia-reload caelestia-hypr-theme caelestia-term-colours ryoku-cmd-grim ryoku-cmd-ocr ryoku-cmd-google-lens ryoku-shell ryoku-hub; do
  install -m755 "$SHELL_DIR/scripts/$s" "$HOME/.local/bin/$s" || warn "no se pudo instalar $s"
done
# El plugin se compila a mano, así que pacman no lo reconstruye cuando cambia
# el soname de algo contra lo que enlaza. Pasó con libcava (.so.0 -> .so.1) y
# dejó el panel sin arrancar. El hook lo revisa tras cada actualización de las
# librerías implicadas, y sólo recompila si de verdad quedó roto.
info "Instalando el hook que recompila el plugin tras actualizar"
if sudo install -m755 "$SHELL_DIR/scripts/caelestia-rebuild-plugin" \
       /usr/local/bin/caelestia-rebuild-plugin \
   && sudo install -Dm644 "$SHELL_DIR/scripts/caelestia-plugin.hook" \
       /etc/pacman.d/hooks/95-caelestia-plugin.hook; then
  ok "hook instalado"
else
  warn "no se pudo instalar el hook; tocará recompilar a mano tras las actualizaciones"
fi

install -Dm644 "$SHELL_DIR/assets/emojis.json" \
  "${XDG_DATA_HOME:-$HOME/.local/share}/caelestia/emojis.json" \
  || warn "no se pudo instalar el catálogo de emojis"
install -Dm644 "$SHELL_DIR/assets/worldclock-cities.json" \
  "${XDG_DATA_HOME:-$HOME/.local/share}/caelestia/worldclock-cities.json" \
  || warn "no se pudo instalar el catálogo de ciudades"
# Las notas fijadas corren como shell aparte (qs -c pins).
ln -sfn "$SHELL_DIR/pins" "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/pins" \
  || warn "no se pudo enlazar la configuración de las notas"
ln -sfn "$SHELL_DIR/annotate" "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/annotate" \
  || warn "no se pudo enlazar el editor de anotaciones"
ln -sfn "$SHELL_DIR/ryoshot" "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/ryoshot" \
  || warn "no se pudo enlazar ryoshot"
ln -sfn "$SHELL_DIR/reloadcover" "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/reloadcover" \
  || warn "no se pudo enlazar la cortina de recarga"
ok "scripts instalados"

cat <<EOF

$(ok "Listo.")

Para PROBARLO sin tocar tu setup actual:

    qs -c caelestia

Se lanza en primer plano; con Ctrl+C vuelve todo como estaba. OkPanel sigue
corriendo aparte y no se pisan.

Si quieres que arranque con la sesión (solo cuando estés convencido), se añade
a ~/.config/hypr/hyprland.lua dentro del hl.on("hyprland.start", ...):

    hl.exec_cmd("qs -c caelestia")

...y se quita de ahí la línea de okpanel.service.
EOF
