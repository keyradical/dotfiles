# dotfiles

Configs for macOS (AeroSpace) and Omarchy (Hyprland on Arch Linux).

Omarchy is the model: the same keys and look on both machines. On Omarchy
these files change only what differs from the Omarchy defaults.

## Install

```bash
git clone git@github.com:keyradical/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install
```

Re-runs are safe.

### What `./install` does and does not do

`./install` links the configs and installs the userspace runtime deps those
configs require unconditionally — dotbot, starship, the zsh plugins and the
Mojo treesitter parser.

It does **not** install OS packages (zsh, tmux, neovim). Install those with
brew on macOS or pacman on Omarchy. `./install` warns at the end if any are missing.

## Overlay repo

A second, private dotfiles repo can add machine-specific files on top. Its own
install runs after this one and links files into these slots, which this repo
ignores:

| Slot | Loaded by |
|---|---|
| `config/zsh/local.d/*.zsh` | the end of `zshrc` |
| `config/git/local` | an `[include]` in `gitconfig` |
| `config/nvim/lua/overlay/plugins/` | `lua/config/lazy.lua`, after `plugins/` |
