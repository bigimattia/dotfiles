# Dotfiles setup

A small interactive setup for Linux and macOS. It configures Git identity, Bitwarden's SSH agent, Zsh, Starship and mise, and optionally workspace shortcuts in a running GNOME or KDE session. It does not install fonts or change your login shell.

```sh
git clone https://github.com/bigimattia/dotfiles.git
cd dotfiles
./setup.sh
```

Git and Bash are required; install Zsh with your system package manager. The setup can install Starship, mise, and zsh-autosuggestions using their upstream installers or repository (requires curl, Git and internet access). Alternatively install them yourself. Ensure `~/.local/bin` is on your PATH; the generated Zsh configuration detects tools already on PATH. To make Zsh your login shell, use `chsh -s "$(command -v zsh)"` where supported.

The setup asks for your Git name and email and the Bitwarden socket. Linux defaults to the Flatpak path used in the original configuration; on macOS the default is the direct-download path. Enter an absolute path or `~/...` for another installation. Enable the SSH agent in Bitwarden's desktop settings, add your public key to your Git host, and check it with `ssh-add -L` in a new Zsh session. See [Bitwarden's SSH agent guide](https://bitwarden.com/help/ssh-agent/) for other paths and signing setup. Git commit signing is not enabled automatically.

Existing Git, Zsh and Starship configuration is backed up next to the original before changes. The small `~/.zshrc` loads `~/.zsh/config.zsh`, which sources separate exports, aliases, Bitwarden socket and plugin files. History lives in `~/.zsh/plugins/history.zsh`, and zsh-autosuggestions is installed in `~/.zsh/plugins/zsh-autosuggestions`. Existing `~/.zsh/aliases.zsh` and `~/.zsh/exports.zsh` are preserved on reruns; setup replaces its managed files and backs up the whole `~/.zsh` directory first. The Starship configuration is copied from the current machine and uses no Nerd Font setup.

On GNOME the optional shortcuts switch workspaces with Super+1–0 and move windows with Super+Shift+1–0; conflicting application shortcuts are cleared. Super+P can separately be freed from the display switcher. On KDE the equivalent Meta shortcuts are written to the global shortcuts configuration and task-manager number shortcuts are cleared; log out and back in to apply them. Create enough workspaces or virtual desktops in desktop settings to use all ten. Other desktops are left untouched.
