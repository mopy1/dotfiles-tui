#!/usr/bin/env bash
# ==============================================================================
# Omarchy Dotfiles & Desktop Migration Installer
# Autor: mopy1 (lmc)
# Objetivo: Replicar entorno Omarchy (Hyprland, XKB, Shell, Wallpapers,
#           Kitty/Foot, Fastfetch, Starship, LazyVim, Tmux, Btop, ZenNotes)
#           de forma segura e idempotente en otra máquina con Omarchy Linux.
#
# NOTA DE SEGURIDAD:
# - NUNCA modifica /usr/share/omarchy/
# - NUNCA sobrescribe ~/.config/hypr/monitors.lua ni estado de monitores
# - NUNCA copia credenciales, API keys ni IDs de micrófono/GPU de la laptop
# - SIEMPRE respalda archivos previos con extensión .bak.<timestamp>
# ==============================================================================

set -euo pipefail

GREEN="\033[1;32m"
BLUE="\033[1;34m"
YELLOW="\033[1;33m"
RED="\033[1;31m"
RESET="\033[0m"

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d%H%M%S)"

DO_PACKAGES=false
DO_CONFIGS=false
DO_WALLPAPERS=false
DO_OMARCHY_STATE=false
DO_NVIM_SYNC=false
DRY_RUN=false

info()    { echo -e "${BLUE}[INFO]${RESET} $*"; }
success() { echo -e "${GREEN}[OK]${RESET} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET} $*"; }
error()   { echo -e "${RED}[ERR]${RESET} $*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./install.sh [opciones]

Sin opciones ejecuta: --configs --wallpapers --omarchy-state --nvim-sync
(No instala paquetes con sudo/AUR a menos que se pase --packages o --full)

Opciones:
  --all            Aplica configs, wallpapers, estado Omarchy y sync de Neovim (default)
  --full           Igual que --all + --packages
  --packages       Instala paquetes base/AUR recomendados (kitty, neovim, lazydocker, yazi, tree, npm, zennotes-bin)
  --configs        Copia configuraciones a ~/.config, ~/.bashrc y scripts a ~/.local/bin (con backup)
  --wallpapers     Copia wallpapers globales + Aether, instala hook y sincroniza en todos los temas
  --omarchy-state  Aplica tema (tokyo-night + instala dracula), fuente, iconos, idioma, defaults y toggles
  --nvim-sync      Sincroniza plugins de LazyVim en modo headless
  --dry-run        Muestra qué se haría sin modificar nada
  -h, --help       Muestra esta ayuda
EOF
}

if [[ $# -eq 0 ]]; then
  DO_CONFIGS=true
  DO_WALLPAPERS=true
  DO_OMARCHY_STATE=true
  DO_NVIM_SYNC=true
else
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --all)
        DO_CONFIGS=true
        DO_WALLPAPERS=true
        DO_OMARCHY_STATE=true
        DO_NVIM_SYNC=true
        ;;
      --full)
        DO_PACKAGES=true
        DO_CONFIGS=true
        DO_WALLPAPERS=true
        DO_OMARCHY_STATE=true
        DO_NVIM_SYNC=true
        ;;
      --packages)      DO_PACKAGES=true ;;
      --configs)       DO_CONFIGS=true ;;
      --wallpapers)    DO_WALLPAPERS=true ;;
      --omarchy-state) DO_OMARCHY_STATE=true ;;
      --nvim-sync)     DO_NVIM_SYNC=true ;;
      --dry-run)       DRY_RUN=true ;;
      -h|--help)       usage; exit 0 ;;
      *)               error "Opción desconocida: $1 (usa --help)" ;;
    esac
    shift
  done
fi

run() {
  if $DRY_RUN; then
    echo -e "${YELLOW}[DRY-RUN]${RESET} $*"
  else
    "$@"
  fi
}

backup_and_copy_file() {
  local src="$1"
  local dest="$2"
  [[ -f "$src" ]] || { warn "No existe origen: $src"; return 0; }
  if $DRY_RUN; then
    echo -e "${YELLOW}[DRY-RUN]${RESET} cp $src -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    if ! cmp -s "$src" "$dest" 2>/dev/null; then
      cp -a "$dest" "${dest}.bak.${TIMESTAMP}"
      warn "Respaldo creado: ${dest}.bak.${TIMESTAMP}"
    fi
  fi
  cp -f "$src" "$dest"
  success "Instalado: $dest"
}

backup_and_copy_dir() {
  local src="$1"
  local dest="$2"
  [[ -d "$src" ]] || { warn "No existe directorio origen: $src"; return 0; }
  if $DRY_RUN; then
    echo -e "${YELLOW}[DRY-RUN]${RESET} sync dir $src -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "${dest}.bak.${TIMESTAMP}"
    warn "Directorio previo respaldado en: ${dest}.bak.${TIMESTAMP}"
  fi
  mkdir -p "$dest"
  cp -a "$src/." "$dest/"
  success "Directorio instalado: $dest"
}

install_packages() {
  info "Instalando paquetes base recomendados para Omarchy..."
  local repo_pkgs=(
    kitty
    neovim
    lazydocker
    yazi
    tree
    openbsd-netcat
    npm
  )

  if command -v omarchy >/dev/null 2>&1; then
    run omarchy pkg add "${repo_pkgs[@]}" || warn "Revisa paquetes de repo oficial manualmente."
    info "Instalando ZenNotes desde AUR (zennotes-bin)..."
    run omarchy pkg aur add zennotes-bin || warn "No se pudo instalar zennotes-bin automáticamente."
  elif command -v pacman >/dev/null 2>&1; then
    run sudo pacman -S --needed --noconfirm "${repo_pkgs[@]}"
  else
    warn "Ni 'omarchy' ni 'pacman' encontrados. Omitiendo instalación de paquetes."
  fi
}

install_configs() {
  info "Desplegando configuraciones de usuario (sin tocar monitors.lua ni /usr/share/omarchy/)..."

  # Scripts locales
  run mkdir -p "$HOME/.local/bin"
  for script in omarchy-sync-global-backgrounds tmux-nota-rapida tmux-scratch-terminal; do
    backup_and_copy_file "$DOTFILES_DIR/bin/$script" "$HOME/.local/bin/$script"
    run chmod +x "$HOME/.local/bin/$script"
  done

  # Shell y Git
  backup_and_copy_file "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc"
  backup_and_copy_file "$DOTFILES_DIR/shell/git-config" "$HOME/.config/git/config"

  # Omarchy shell, fuente base, idioma y hooks
  backup_and_copy_file "$DOTFILES_DIR/omarchy/shell.json" "$HOME/.config/omarchy/shell.json"
  backup_and_copy_file "$DOTFILES_DIR/omarchy/shell.toml" "$HOME/.config/omarchy/shell.toml"
  backup_and_copy_file "$DOTFILES_DIR/omarchy/language" "$HOME/.config/omarchy/language"

  run mkdir -p "$HOME/.config/omarchy/hooks/theme-set.d"
  for hook in 20-zennotes-sync 30-global-backgrounds; do
    backup_and_copy_file \
      "$DOTFILES_DIR/omarchy/hooks/theme-set.d/$hook" \
      "$HOME/.config/omarchy/hooks/theme-set.d/$hook"
    run chmod +x "$HOME/.config/omarchy/hooks/theme-set.d/$hook"
  done

  # Hyprland (solo overrides de usuario portables; monitors.lua queda intacto)
  for hf in bindings.lua input.lua looknfeel.lua; do
    backup_and_copy_file "$DOTFILES_DIR/config/hypr/$hf" "$HOME/.config/hypr/$hf"
  done

  # Teclado XKB personalizado (Vim arrows + acentos español en Right Alt)
  backup_and_copy_dir "$DOTFILES_DIR/config/xkb" "$HOME/.config/xkb"

  # Terminales
  backup_and_copy_file "$DOTFILES_DIR/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
  backup_and_copy_file "$DOTFILES_DIR/config/foot/foot.ini" "$HOME/.config/foot/foot.ini"
  backup_and_copy_file "$DOTFILES_DIR/config/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
  backup_and_copy_file "$DOTFILES_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"

  # Prompt & Fastfetch (incluyendo imágenes)
  backup_and_copy_file "$DOTFILES_DIR/config/starship.toml" "$HOME/.config/starship.toml"
  backup_and_copy_dir "$DOTFILES_DIR/config/fastfetch" "$HOME/.config/fastfetch"

  # Suite TUI: Neovim, Tmux, Btop
  backup_and_copy_dir "$DOTFILES_DIR/config/nvim" "$HOME/.config/nvim"
  backup_and_copy_file "$DOTFILES_DIR/config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
  backup_and_copy_file "$DOTFILES_DIR/config/btop/btop.conf" "$HOME/.config/btop/btop.conf"

  # ZenNotes (se aplica si ya está instalado o se deja listo)
  backup_and_copy_file "$DOTFILES_DIR/config/zennotes/config.toml" "$HOME/.config/zennotes/config.toml"

  # Si Superwhisper NO está instalado en esta PC, limpia superwhisper.panel del tray solo si falla o avisa
  if ! command -v superwhisper >/dev/null 2>&1; then
    warn "Superwhisper no detectado aún. Si no lo vas a instalar, puedes quitar superwhisper.panel de ~/.config/omarchy/shell.json."
  fi
}

install_wallpapers() {
  info "Instalando fondos de pantalla globales y colección Aether..."

  local global_dir="$HOME/.config/omarchy/backgrounds/_global"
  local aether_dir="$HOME/Wallpapers/Aether"

  run mkdir -p "$global_dir" "$aether_dir"
  if $DRY_RUN; then
    echo -e "${YELLOW}[DRY-RUN]${RESET} cp $DOTFILES_DIR/wallpapers/global/* -> $global_dir/"
    echo -e "${YELLOW}[DRY-RUN]${RESET} cp $DOTFILES_DIR/wallpapers/aether/* -> $aether_dir/"
  else
    cp -f "$DOTFILES_DIR/wallpapers/global/"* "$global_dir/"
    cp -f "$DOTFILES_DIR/wallpapers/aether/"* "$aether_dir/"
  fi
  success "Wallpapers copiados a $global_dir y $aether_dir"

  # Asegurar script y hook instalados incluso si se llamó solo --wallpapers
  run mkdir -p "$HOME/.local/bin" "$HOME/.config/omarchy/hooks/theme-set.d"
  backup_and_copy_file "$DOTFILES_DIR/bin/omarchy-sync-global-backgrounds" "$HOME/.local/bin/omarchy-sync-global-backgrounds"
  run chmod +x "$HOME/.local/bin/omarchy-sync-global-backgrounds"
  backup_and_copy_file "$DOTFILES_DIR/omarchy/hooks/theme-set.d/30-global-backgrounds" "$HOME/.config/omarchy/hooks/theme-set.d/30-global-backgrounds"
  run chmod +x "$HOME/.config/omarchy/hooks/theme-set.d/30-global-backgrounds"

  # Sincronizar symlinks hacia TODOS los temas de Omarchy
  info "Sincronizando fondos globales en todos los temas de Omarchy..."
  run "$HOME/.local/bin/omarchy-sync-global-backgrounds"
  success "Fondos globales enlazados en todos los temas."
}

apply_omarchy_state() {
  if ! command -v omarchy >/dev/null 2>&1; then
    warn "Comando 'omarchy' no encontrado. Omitiendo aplicación de estado Omarchy."
    return 0
  fi

  info "Aplicando estado de Omarchy (temas, fuente, iconos, idioma, defaults y toggles)..."

  # Instalar tema extra Dracula si no existe
  if [[ ! -d "$HOME/.config/omarchy/themes/dracula" ]]; then
    info "Instalando tema extra Dracula..."
    run omarchy theme install https://github.com/catlee/omarchy-dracula-theme || warn "No se pudo instalar el tema dracula (sin red?)."
  fi

  # Idioma, fuente, iconos, tamaño de texto
  run omarchy language es-MX || warn "No se pudo aplicar idioma es-MX."
  run omarchy font set "JetBrainsMono Nerd Font" || warn "No se pudo aplicar JetBrainsMono Nerd Font."
  run omarchy icons set Papercraft || warn "No se pudo aplicar iconos Papercraft."
  run omarchy display text size 10 || warn "No se pudo aplicar display text size 10."

  # Aplicaciones por defecto (solo si están instaladas)
  if command -v kitty >/dev/null 2>&1; then
    run omarchy default terminal kitty || true
  else
    warn "Kitty no está instalado todavía; omite 'omarchy default terminal kitty' hasta instalarlo."
  fi

  if command -v google-chrome-stable >/dev/null 2>&1 || command -v google-chrome >/dev/null 2>&1; then
    run omarchy default browser chrome || true
  fi

  # Reaplicar shell.json y kitty/foot overrides tras posibles cambios de font/display
  backup_and_copy_file "$DOTFILES_DIR/omarchy/shell.json" "$HOME/.config/omarchy/shell.json"
  backup_and_copy_file "$DOTFILES_DIR/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
  backup_and_copy_file "$DOTFILES_DIR/config/foot/foot.ini" "$HOME/.config/foot/foot.ini"

  # Toggles de apariencia (dock oculto, fullscreen desktop = barra oculta + sin gaps, ventanas opacas por defecto)
  run omarchy dock visibility off || true
  run omarchy toggle fullscreen desktop on || true
  run omarchy hyprland window transparency opaque || true

  # Aplicar tema principal Tokyo Night (dispara hooks: zennotes-sync y global-backgrounds)
  run omarchy theme set tokyo-night || warn "No se pudo aplicar tema tokyo-night."

  # Re-sincronizar fondos globales (incluyendo dracula si se instaló) y fijar fondo activo exacto
  if [[ -x "$HOME/.local/bin/omarchy-sync-global-backgrounds" ]]; then
    run "$HOME/.local/bin/omarchy-sync-global-backgrounds"
  fi

  local active_bg="$HOME/.config/omarchy/backgrounds/_global/palette-1920x1080-1797401893712.png"
  if [[ -f "$active_bg" ]]; then
    run omarchy theme bg set "$active_bg" || warn "No se pudo fijar el fondo activo automáticamente."
  fi

  # Recargar Hyprland y validar errores si hay sesión activa
  if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    info "Recargando Hyprland y validando configuración..."
    run hyprctl reload || true
    if ! $DRY_RUN; then
      local errs
      errs="$(hyprctl configerrors 2>/dev/null || true)"
      if [[ -n "$errs" ]]; then
        warn "hyprctl configerrors reportó avisos/errores:"
        echo "$errs"
      else
        success "Hyprland recargado sin errores de configuración."
      fi
    fi
  fi

  success "Estado de Omarchy aplicado."
}

sync_nvim() {
  if command -v nvim >/dev/null 2>&1; then
    info "Sincronizando plugins de Neovim (LazyVim) en modo headless..."
    run nvim --headless "+Lazy! sync" +qa || warn "Lazy sync terminó con avisos; abre nvim para completar."
    success "Plugins de Neovim sincronizados."
  else
    warn "Neovim no instalado; omitiendo sync de LazyVim."
  fi
}

echo -e "${GREEN}========================================================${RESET}"
echo -e "${GREEN}  ⚡ Omarchy Dotfiles & Desktop Migration Installer      ${RESET}"
echo -e "${GREEN}========================================================${RESET}"

$DO_PACKAGES      && install_packages
$DO_CONFIGS       && install_configs
$DO_WALLPAPERS    && install_wallpapers
$DO_OMARCHY_STATE && apply_omarchy_state
$DO_NVIM_SYNC     && sync_nvim

echo ""
echo -e "${GREEN}========================================================${RESET}"
echo -e "${GREEN}  ✅ Proceso finalizado                                  ${RESET}"
echo -e "${GREEN}========================================================${RESET}"
echo "Revisa AI_INSTALL.md para pasos de adaptación de escritorio (monitores, Superwhisper, Git, Vault/MCPs)."
