#!/usr/bin/env bash
set -euo pipefail

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
[[ -t 0 ]] || { echo 'Run this setup interactively in a terminal.' >&2; exit 1; }
command -v git >/dev/null || { echo 'Install Git and rerun setup.' >&2; exit 1; }
ask() { local answer; read -r -p "$1 [y/N] " answer; [[ $answer == [yY] || $answer == [yY][eE][sS] ]]; }
backup() {
  if [[ -e $1 || -L $1 ]]; then
    local dest="$1.backup.$(date +%Y%m%d%H%M%S)" n=0
    while [[ -e $dest || -L $dest ]]; do n=$((n+1)); dest="$1.backup.$(date +%Y%m%d%H%M%S).$n"; done
    cp -RP "$1" "$dest"
    printf 'Backed up %s to %s\n' "$1" "$dest"
  fi
}
read -r -p "Git name [$(git config --global user.name || true)]: " name
name=${name:-$(git config --global user.name || true)}
read -r -p "Git email [$(git config --global user.email || true)]: " email
email=${email:-$(git config --global user.email || true)}
[[ -n $name && -n $email ]] || { echo 'Git name and email are required.' >&2; exit 1; }
if [[ $(uname -s) == Linux ]]; then default_sock="$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"; else default_sock="$HOME/.bitwarden-ssh-agent.sock"; fi
read -r -p "Bitwarden SSH socket [$default_sock]: " socket
socket=${socket:-$default_sock}
case "$socket" in '~/'*) socket="$HOME/${socket:2}" ;; /*) ;; *) echo 'Use an absolute socket path or ~/path.' >&2; exit 1 ;; esac

mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share"
backup "$HOME/.gitconfig"
git config --global user.name "$name"
git config --global user.email "$email"
backup "$HOME/.zshrc"
cp "$root/config/zshrc" "$HOME/.zshrc"
backup "$HOME/.config/starship.toml"
cp "$root/config/starship.toml" "$HOME/.config/starship.toml"
backup "$HOME/.zsh"
mkdir -p "$HOME/.zsh/plugins"
cp "$root/config/zsh/config.zsh" "$root/config/zsh/plugins.zsh" "$HOME/.zsh/"
cp "$root/config/zsh/plugins/history.zsh" "$HOME/.zsh/plugins/history.zsh"
# Keep personal aliases and exports across runs.
[[ -e "$HOME/.zsh/aliases.zsh" ]] || printf '# Add personal aliases here.\n' > "$HOME/.zsh/aliases.zsh"
[[ -e "$HOME/.zsh/exports.zsh" ]] || printf '# Add personal exports here.\n' > "$HOME/.zsh/exports.zsh"
printf 'export PATH="$HOME/.local/bin:$PATH"\nexport SSH_AUTH_SOCK=%q\n' "$socket" > "$HOME/.zsh/bitwarden.zsh"

# Official installers put binaries in ~/.local/bin; dependencies can also be preinstalled.
export PATH="$HOME/.local/bin:$PATH"
if ! command -v zsh >/dev/null; then echo 'Install zsh with your system package manager.'; fi
if ! command -v starship >/dev/null; then
  if ask 'Install Starship using its official installer?'; then
    command -v curl >/dev/null || { echo 'curl is required.' >&2; exit 1; }
    tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
    curl -fsSL https://starship.rs/install.sh -o "$tmp"
    sh "$tmp" --yes --bin-dir "$HOME/.local/bin"
    rm -f "$tmp"; trap - EXIT
  fi
fi
if ! command -v mise >/dev/null; then
  if ask 'Install mise using its official installer?'; then
    command -v curl >/dev/null || { echo 'curl is required.' >&2; exit 1; }
    tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
    curl -fsSL https://mise.run -o "$tmp"
    sh "$tmp"
    rm -f "$tmp"; trap - EXIT
  fi
fi
if [[ ! -e "$HOME/.zsh/plugins/zsh-autosuggestions" ]]; then
  if ask 'Install zsh-autosuggestions?'; then
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.zsh/plugins/zsh-autosuggestions"
  fi
fi

if [[ $(uname -s) == Linux ]]; then
  desktop=":${XDG_CURRENT_DESKTOP:-}:"
  case "${desktop,,}" in
    *:gnome:*|*:ubuntu:*)
      if command -v gsettings >/dev/null && ask 'Set GNOME workspace shortcuts (Super+1–0 and Super+Shift+1–0)?'; then
        for i in {1..10}; do
          key=$i; [[ $i == 10 ]] && key=0
          gsettings set org.gnome.desktop.wm.keybindings "switch-to-workspace-$i" "['<Super>$key']"
          gsettings set org.gnome.desktop.wm.keybindings "move-to-workspace-$i" "['<Shift><Super>$key']"
          if (( i < 10 )); then gsettings set org.gnome.shell.keybindings "switch-to-application-$i" '[]'; fi
        done
      fi
      if command -v gsettings >/dev/null && ask 'Free Super+P from the GNOME display switcher?'; then
        gsettings set org.gnome.mutter.keybindings switch-monitor "['XF86Display']"
      fi ;;
    *:kde:*)
      writer=$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)
      if [[ -n $writer ]] && ask 'Set KDE workspace shortcuts (Meta+1–0 and Meta+Shift+1–0)?'; then
        file="${XDG_CONFIG_HOME:-$HOME/.config}/kglobalshortcutsrc"
        backup "$file"
        for i in {1..10}; do
          key=$i; [[ $i == 10 ]] && key=0
          "$writer" --file "$file" --group kwin --key "Switch to Desktop $i" "Meta+$key,none,Switch to Desktop $i"
          "$writer" --file "$file" --group kwin --key "Window to Desktop $i" "Meta+Shift+$key,none,Window to Desktop $i"
        done
        for i in {1..10}; do "$writer" --file "$file" --group plasmashell --key "activate task manager entry $i" "none,none,Activate Task Manager Entry $i"; done
        echo 'Log out and back in to load KDE shortcuts. Create additional virtual desktops in System Settings if needed.'
      elif [[ -z $writer ]]; then echo 'KDE shortcut configuration tool not found; install kwriteconfig and rerun.'; fi ;;
  esac
fi
printf '\nSetup complete. Start a new zsh session; enable the SSH agent in Bitwarden and test with ssh-add -L.\n'
