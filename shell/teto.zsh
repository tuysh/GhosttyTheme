# 重音テト × Gruvbox — colores del shell a juego con Ghostty
# Se carga desde ~/.zshrc. Solo toca colores; no cambia el prompt.

_teto_fzf_colors="fg:#a89984,fg+:#fbf1c7,bg:-1,bg+:#3c3836,hl:#e84a6f,hl+:#f4708e"
_teto_fzf_colors+=",info:#d79921,prompt:#e84a6f,pointer:#e84a6f,marker:#f2a6c8"
_teto_fzf_colors+=",spinner:#f2a6c8,header:#83a598,border:#a92f50,gutter:-1"

# fzf (Ctrl+R, Ctrl+T, etc.)
export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:+$FZF_DEFAULT_OPTS }--color=${_teto_fzf_colors} --prompt='❯ ' --pointer='▌' --marker='♪' --border=rounded"

# fzf-tab (menú de autocompletado)
zstyle ':fzf-tab:*' fzf-flags "--color=${_teto_fzf_colors}" --prompt='❯ ' --pointer='▌' --marker='♪'
zstyle ':fzf-tab:*' prefix ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

unset _teto_fzf_colors

# Páginas de man con colores Teto/Gruvbox
export LESS_TERMCAP_mb=$'\e[1;38;2;232;74;111m'
export LESS_TERMCAP_md=$'\e[1;38;2;232;74;111m'
export LESS_TERMCAP_us=$'\e[4;38;2;242;166;200m'
export LESS_TERMCAP_so=$'\e[38;2;29;32;33;48;2;250;189;47m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
