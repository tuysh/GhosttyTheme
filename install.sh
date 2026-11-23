#!/usr/bin/env bash
# Copia el tema a ~/.config/ghostty. Vuelve a ejecutarlo tras editar algo aquí
# y luego recarga Ghostty con Ctrl + Shift + ,
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"

mkdir -p "$dest"/{themes,shaders,gtk,shell}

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

echo "instalado en $dest"
ghostty +validate-config && echo "config válida ✓"
