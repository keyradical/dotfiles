# Fresh install: Linux (Omarchy)

The steps that `./install` does not do. Add each new step here.

1. Install zsh and make it the login shell:
   `sudo pacman -S zsh && chsh -s /usr/bin/zsh`.
2. After `./install`, run `omarchy-install-terminal kitty`. It makes kitty the
   default terminal and keeps our kitty config.
3. After each Omarchy update, read the "Preserving symlink-managed ..."
   messages. That update did not change a linked file, so make the change by
   hand if you want it.
4. Turn on our Omarchy plugins: `omarchy plugin enable keyradical.keyboard-layout`
   and `omarchy plugin enable keyradical.auto-suspend`.
5. ROG Flow X13 only, for screen rotation: `sudo pacman -S iio-sensor-proxy`.
