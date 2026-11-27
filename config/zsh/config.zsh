# Keep shell configuration together in ~/.zsh.
ZSH_CONFIG_DIR="${${(%):-%x}:a:h}"
source "$ZSH_CONFIG_DIR/exports.zsh"
source "$ZSH_CONFIG_DIR/bitwarden.zsh"
source "$ZSH_CONFIG_DIR/aliases.zsh"
source "$ZSH_CONFIG_DIR/plugins.zsh"
