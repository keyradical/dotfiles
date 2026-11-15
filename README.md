# dotfiles

Configs for macOS with AeroSpace.

## Install

```bash
git clone git@github.com:keyradical/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install
```

Re-runs are safe.

### What `./install` does and does not do

`./install` links the configs and installs the userspace runtime deps those
configs require unconditionally — dotbot, starship, the zsh plugins, and
TPM + tmux plugins.

It does **not** install OS packages (zsh, tmux, neovim). Install those with
brew. `./install` warns at the end if any are missing.
