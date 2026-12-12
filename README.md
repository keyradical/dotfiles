# dotfiles

```bash
git clone git@github.com:keyradical/dotfiles.git ~/.dotfiles/dotfiles
cd ~/.dotfiles/dotfiles
./install
```

You can run `./install` again at any time. A second run changes nothing.

## Fresh setup

These are the steps that `./install` does not do. Add each new step here.
Things to try and open items are in [NOTES.md](NOTES.md).

### Mac

1. Install Homebrew before `./install`.
2. Install AeroSpace: `brew install --cask nikitabobko/tap/aerospace`. Give it
   Accessibility access (System Settings › Privacy & Security › Accessibility).
3. Run `hosts/mac/macos.sh`. It sets Cmd+I for the language switch and the
   Omarchy screenshot keys, and turns off the Mission Control Ctrl+number keys.
4. Caps Lock as Ctrl: System Settings › Keyboard › Keyboard Shortcuts ›
   Modifier Keys › Caps Lock key → Control. Do this for each keyboard.
5. External PC keyboards: do not swap Option and Command. Then Win = Cmd and
   Alt = Option, the same keys as on the laptop.
6. Keep the menu bar visible (Control Center › Automatically hide and show the
   menu bar › Never). SketchyBar shows the workspace numbers in it.
7. Polish letters: add the Polish Pro input source (System Settings › Keyboard ›
   Input Sources). Type the letters with right Option.

### Omarchy laptop

1. Install zsh and make it the login shell:
   `sudo pacman -S zsh && chsh -s /usr/bin/zsh`.
2. After `./install`, run `omarchy-install-terminal kitty`. It makes kitty the
   default terminal and keeps our kitty config.
3. After each Omarchy update, read the "Preserving symlink-managed ..."
   messages. That update did not change a linked file, so make the change by
   hand if you want it.
