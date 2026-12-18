# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

# Add your own exports, aliases, and functions here.
#
# ZenNotes Vault & Nota Rápida
export VAULT_PATH="$HOME/Documents/zen-vault"
export NOTA_RAPIDA="$VAULT_PATH/quick/nota-rapida.md"

nota() {
  if [ -n "$TMUX" ]; then
    tmux display-popup -d "$VAULT_PATH" -w 85% -h 85% -E "$HOME/.local/bin/tmux-nota-rapida"
  else
    nvim "$NOTA_RAPIDA"
  fi
}

alias vault='(cd "$VAULT_PATH" && nvim .)'
alias vault-sync='"$HOME/Projects/vault-brain/.venv/bin/python" "$HOME/Projects/vault-brain/sync_vault.py" --sync'
alias cl='clear'
alias lg='lazygit'
alias lzd='lazydocker'

# Docker bajo demanda (apagado por defecto para ahorrar RAM y batería)
dockon() {
  sudo systemctl start docker.socket docker.service && echo "Docker ON"
}
dockoff() {
  sudo systemctl stop docker.service docker.socket containerd.service && echo "Docker OFF"
}
dockstatus() {
  printf "docker.service=%s  docker.socket=%s  containerd=%s\n" \
    "$(systemctl is-active docker.service)" \
    "$(systemctl is-active docker.socket)" \
    "$(systemctl is-active containerd.service)"
}
