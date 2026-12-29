# XDG
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Golang
export PATH="$PATH:$HOME/go/bin"

# Krew
export PATH="$PATH:$HOME/.krew/bin"

# rbenv
export PATH=${PATH}:~/.rbenv/shims

# CLI
export EDITOR="vim"
export VISUAL="$EDITOR"
export PAGER="less"
export LESS="-FR"
export MANPAGER="less -R"

# Configs
export STARSHIP_CONFIG="$HOME/.config/starship/config.toml"

export KUBECONFIG=~/.kube/config:~/.kube/config_dm-gcp-use-prod:~/.kube/config_dm-ma2-dev:~/.kube/config_dm-ma2-prod:~/.kube/config_et-am1-prod:~/.kube/config_et-gcp-use-prod:~/.kube/config_et-la1-prod:~/.kube/config_et-ma2-prod-migrate:~/.kube/config_et-ma2-prod:~/.kube/config_plat-ma2-test:~/.kube/config_sre-ma2-prod

# Secrets
[[ -r ~/.zshenv.local ]] && source ~/.zshenv.local
