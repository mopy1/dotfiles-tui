# ⚡ Omarchy Dotfiles & TUI Suite

Respaldo completo y portable de mi entorno **Omarchy Linux** (Arch Linux + Hyprland + Quickshell) listo para replicar desde mi laptop hacia mi **PC de escritorio** (u otra instalación limpia de Omarchy), con **guía estructurada para que una IA ejecute la migración completa de forma segura**.

---

## 🤖 Instalar en tu PC de Escritorio usando una IA

En tu PC de escritorio con Omarchy recién instalado, clona este repo y pásale este prompt a tu agente de IA (Antigravity / Claude Code / Codex / OpenCode):

```bash
git clone https://github.com/mopy1/dotfiles-tui.git ~/Projects/dotfiles-tui
cd ~/Projects/dotfiles-tui
```

> **Prompt para pegar a la IA en la PC de escritorio:**
> *"Lee `AI_INSTALL.md` en `~/Projects/dotfiles-tui` y aplica toda la configuración de mi entorno Omarchy y fondos de pantalla en esta PC de escritorio, siguiendo las fases y adaptando monitores, GPU y audio al hardware de esta PC."*

---

## 🚀 Instalación Manual Rápida (Omarchy Linux)

```bash
git clone https://github.com/mopy1/dotfiles-tui.git ~/Projects/dotfiles-tui
cd ~/Projects/dotfiles-tui

# 1) Ver qué haría sin tocar nada (opcional)
./install.sh --all --dry-run

# 2) Instalar paquetes base + ZenNotes (AUR) + configs + fondos + estado Omarchy + Neovim
./install.sh --full
```

También puedes correr fases por separado:
- `./install.sh --packages` — Instala `kitty`, `neovim`, `lazydocker`, `yazi`, `tree`, `openbsd-netcat`, `npm` y `zennotes-bin` (AUR).
- `./install.sh --configs` — Copia configs a `~/.config/`, `~/.bashrc` y scripts a `~/.local/bin/` (siempre respalda previos en `.bak.<timestamp>`).
- `./install.sh --wallpapers` — Instala los 13 fondos globales (incluyendo el live wallpaper `.mp4`) + 8 de Aether y los enlaza en todos los temas de Omarchy.
- `./install.sh --omarchy-state` — Aplica tema `Tokyo Night` (e instala `dracula`), fuente `JetBrainsMono Nerd Font`, iconos `Papercraft`, idioma `es-MX`, terminal `kitty`, barra oculta + sin gaps (`fullscreen desktop on`), dock oculto, ventanas opacas + fondo activo exacto.
- `./install.sh --nvim-sync` — Sincroniza plugins de LazyVim.

---

## 🎨 Qué Incluye Este Entorno

- **Omarchy Look & Feel:**
  - Tema activo: **Tokyo Night** + tema extra **Dracula** (`catlee/omarchy-dracula-theme`)
  - Fuente: **JetBrainsMono Nerd Font** (`base-size = 10`, idioma `es-MX`)
  - Iconos: **Papercraft**
  - Modo escritorio limpio: **Fullscreen Desktop** (barra superior oculta + sin gaps ni bordes), **Dock oculto**, ventanas opacas por defecto + efecto **frosted glass blur con granulado** en ventanas transparentes (`kitty`).
  - **Sistema de Fondos Globales:** 13 fondos en `~/.config/omarchy/backgrounds/_global/` (12 imágenes + 1 live `.mp4`) + 8 de Aether en `~/Wallpapers/Aether/`, sincronizados automáticamente a todos los temas mediante hook `30-global-backgrounds`.
- **Hyprland & Teclado XKB Personalizado (`~/.config/xkb/`):**
  - `Caps Lock` ➔ `Ctrl`
  - `Shift Izq + Shift Der` ➔ toggle `Caps Lock` (un solo `Shift` lo cancela)
  - `Alt Derecho + h/j/k/l` ➔ flechas Vim (preserva `Shift` para seleccionar texto)
  - `Alt Derecho + n/a/e/i/o/u/?/!` ➔ `ñ á é í ó ú ¿ ¡` en teclado US ANSI sin teclas muertas
  - `ALT + SHIFT + H/J/K/L` ➔ enfocar ventana izquierda/abajo/arriba/derecha
  - `ALT + SHIFT + 1..0` ➔ cambiar de workspace 1 a 10
  - `SUPER + SHIFT + O` ➔ abrir/enfocar **ZenNotes** (reemplaza Obsidian)
  - `Ctrl Derecho` (mantener) ➔ dictado push-to-talk (**Superwhisper**)
- **Terminales & Prompt:**
  - **Kitty** (default): opacidad `0.50` + blur frosted glass + estela fluida de cursor (`cursor_trail`) + padding `0 4`
  - **Foot** (respaldo): `alpha = 0.92`, `pad = 4x0`, `JetBrainsMono 10`
  - **Alacritty** y **Ghostty** ajustados + **Starship** (`add_newline = false`)
  - **Fastfetch** personalizado con logo gráfico (`kitty-icat` + `head.png`)
- **Suite TUI & Editor:**
  - **Neovim (LazyVim):** hotreload de tema Omarchy, transparencia, `lualine` transparente, Vault/Obsidian, Markdown (`render-markdown` + `leaf`), `tmux-navigator`, `sqmeow`, `kulala`, LSP, Java, Flutter, Blink, LeetCode.
  - **Tmux:** Prefix `Ctrl + b`, navegación unificada `Ctrl + h/j/k/l` con Neovim/fzf/vi-sql, splits `|` y `-`, popup de nota rápida (`Ctrl + b n`) y terminal flotante (`Ctrl + b t`).
  - **Btop**, **Lazygit**, **Lazydocker**, **Yazi**, **ZenNotes** (modo Vim `jk`, tema `custom-omarchy` sincronizado automáticamente por hook `20-zennotes-sync`).
  - **Shell (`~/.bashrc`):** aliases `nota`, `vault`, `vault-sync`, `lg`, `lzd`, `cl` y control de Docker bajo demanda (`dockon`, `dockoff`, `dockstatus`).

---

## 🗂️ Estructura del Repositorio

```text
dotfiles-tui/
├── README.md                      # Resumen humano + prompt listo para la IA de escritorio
├── AI_INSTALL.md                  # Playbook completo paso a paso para la IA migradora
├── AGENTS.md                      # Punto de entrada para agentes de código
├── install.sh                     # Instalador modular, seguro e idempotente para Omarchy
├── bin/                           # Scripts en ~/.local/bin/
│   ├── omarchy-sync-global-backgrounds
│   ├── tmux-nota-rapida
│   └── tmux-scratch-terminal
├── shell/
│   ├── .bashrc                    # Aliases Vault, Nota Rápida y Docker bajo demanda ($HOME)
│   └── git-config                 # ~/.config/git/config (sin email personal hardcodeado)
├── omarchy/
│   ├── shell.json                 # Barra, reloj/elsewhen, dock off, tray
│   ├── shell.toml                 # base-size = 10
│   ├── language                   # es-MX
│   └── hooks/theme-set.d/
│       ├── 20-zennotes-sync       # Sincroniza paleta Omarchy -> ZenNotes
│       └── 30-global-backgrounds  # Enlaza fondos _global en cada cambio de tema
├── config/
│   ├── hypr/                      # bindings.lua, input.lua, looknfeel.lua (NO monitors.lua)
│   ├── xkb/                       # Reglas XKB (Vim arrows + acentos español)
│   ├── kitty/                     # kitty.conf (frosted glass + cursor trail)
│   ├── foot/                      # foot.ini
│   ├── alacritty/                 # alacritty.toml
│   ├── ghostty/                   # config
│   ├── starship.toml              # Prompt compacto
│   ├── fastfetch/                 # config.jsonc + imágenes (head.png, emblem)
│   ├── nvim/                      # LazyVim completo (rutas portables con ~)
│   ├── tmux/                      # tmux.conf (rutas portables con $HOME)
│   ├── btop/                      # btop.conf
│   ├── zennotes/                  # config.toml
│   ├── fievel/                    # Config y servicio opcional de mouse con teclado
│   ├── superwhisper/              # Plantilla sanitizada (sin mic PCI ni credenciales)
│   └── agents/                    # Plantillas sanitizadas de AGENTS.md y MCPs
└── wallpapers/
    ├── global/                    # 13 fondos globales (12 imágenes + 1 live .mp4)
    └── aether/                    # 8 fondos Aether (dark/light 2k-8k)
```
