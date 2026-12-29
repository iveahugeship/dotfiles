# iveahugeship's dotfiles

## Components

### General

```
brew install \
  karabiner-elements \
  raycast \
  keka \
  iina \
  ardia \
  qbittorrent \
  rex \
  zed
```

### Terminal

```
brew install \
  zsh antigen starship
```

### CLI

```
brew install \
  git \
  tree \
  mtr 
```

### LLM

```
brew install \
  ollama \
  claude-code \
  furkankly/tap/zoetrope \
  npx
```

### Kubernetes

```
brew install \
  docker-desktop \
  kubernetes-cli \
  krew \
  sofka

krew install ctx
```

## Installation

Just install general components. Then copy dotfiles to your home directory.
Also you can make symlinks to dotfiles. This way is prefered:

```
ln -sf $(pwd)/.zshrc ~/
ln -sf $(pwd)/.config/zsh ~/.config
ln -sf $(pwd)/.config/rex ~/.config
```
