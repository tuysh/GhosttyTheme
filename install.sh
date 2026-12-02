#!/usr/bin/env bash
# Copia el tema a ~/.config/ghostty. Vuelve a ejecutarlo tras editar algo aquí
# y luego recarga Ghostty con Ctrl + Shift + ,
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"

mkdir -p "$dest"/{themes,shaders,gtk,shell,bin}

if [[ -f "$dest/config.ghostty" && ! -f "$dest/config.ghostty.bak" ]] \
   && ! cmp -s "$src/config.ghostty" "$dest/config.ghostty"; then
  cp "$dest/config.ghostty" "$dest/config.ghostty.bak"
  echo "copia de seguridad: $dest/config.ghostty.bak"
fi

cp "$src/config.ghostty"        "$dest/config.ghostty"
cp "$src/themes/teto-gruvbox"   "$dest/themes/"
cp "$src"/shaders/*.glsl        "$dest/shaders/"
cp "$src/gtk/teto.css"          "$dest/gtk/"
cp "$src/shell/teto.zsh"        "$dest/shell/"

install -m 755 "$src/bin/teto-power" "$dest/bin/"

ghostty +validate-config && echo "config válida ✓"

# Servicio que vigila el cargador y cambia los shaders
unit="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
mkdir -p "$unit"
cp "$src/systemd/teto-power.service" "$unit/"
systemctl --user daemon-reload
systemctl --user enable --now teto-power.service >/dev/null
systemctl --user restart teto-power.service

echo "instalado en $dest ($("$dest/bin/teto-power" status))"
