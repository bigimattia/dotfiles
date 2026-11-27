source "$ZSH_CONFIG_DIR/plugins/history.zsh"

if [[ -r "$ZSH_CONFIG_DIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$ZSH_CONFIG_DIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if command -v mise >/dev/null; then
  eval "$(mise activate zsh)"
fi

if command -v starship >/dev/null; then
  eval "$(starship init zsh)"
fi
