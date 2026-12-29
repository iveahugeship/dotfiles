# Emacs keymap (EDITOR=vim makes zsh default to viins)
bindkey -e

# Word jumps for alt+arrows (CSI 1;3 D/C) and ctrl+arrows (CSI 1;5 D/C)
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
