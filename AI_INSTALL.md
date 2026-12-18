# 🤖 Guía de Instalación y Migración para la IA (Omarchy Laptop ➔ PC de Escritorio)

> **AUDIENCIA:** Este documento está escrito específicamente para el **agente de IA** que corre en la **PC de escritorio con Omarchy Linux recién instalado**.
> **OBJETIVO:** Replicar de forma fiel, segura e idempotente el entorno Omarchy de la laptop del usuario (configs, atajos, teclado XKB, tema, toggles visuales, terminales, Fastfetch, LazyVim, Tmux, ZenNotes y todos los fondos de pantalla), **adaptando inteligentemente** lo que depende del hardware de escritorio.

---

## 0. Reglas Críticas de Seguridad (LEER ANTES DE TOCAR NADA)

1. **Lee primero la skill `omarchy` instalada en la máquina destino** (`/usr/share/omarchy/default/agents/skills/omarchy/SKILL.md` o `~/.agents/skills/omarchy/SKILL.md`) antes de editar cualquier archivo en `~/.config/hypr/` o `~/.config/omarchy/`.
2. **NUNCA modifiques archivos dentro de `/usr/share/omarchy/`** (solo lectura). Toda personalización vive en `~/.config/` y `~/.local/`.
3. **NUNCA copies ajustes de hardware de la laptop:**
   - NO toques `~/.config/hypr/monitors.lua` ni `~/.local/state/omarchy/monitors/` con valores de la laptop.
   - NO instales drivers Intel (`intel-ucode`, `lib32-vulkan-intel`) si la PC de escritorio tiene CPU/GPU AMD o NVIDIA.
   - NO configures perfiles de batería (`omarchy powerprofiles set battery ...`) en una PC de escritorio.
   - NO pongas el ID PCI del micrófono de la laptop en Superwhisper; usa el micrófono por defecto de la PC de escritorio.
4. **NUNCA hardcodees `/home/lmc`**: todos los archivos de este repo ya usan `$HOME` o `~`. Mantén esa portabilidad.
5. **Elevación de privilegios:** usa `sudo` solo si tienes terminal interactiva; si corres sin TTY interactivo, usa `omarchy pkg add` / `omarchy-pkg-add-curated` o `pkexec` anunciando motivo con `omarchy-shell -q omarchy.polkit expect ...`.
6. **Validación obligatoria de Hyprland:** tras cualquier cambio en `~/.config/hypr/*.lua`, ejecuta `hyprctl reload && hyprctl configerrors` y asegúrate de que la salida de errores quede **vacía**.

---

## 1. Mapa de Qué Copiar Igual vs. Qué Adaptar en Escritorio

| Área | Acción en PC de Escritorio | Notas clave |
|---|---|---|
| **Hyprland (`bindings.lua`, `input.lua`, `looknfeel.lua`)** | **Copiar idéntico** | Atajos ZenNotes/Dictado/`ALT+SHIFT+HJKL/1..0`, XKB y blur frosted glass para Kitty. |
| **Hyprland (`monitors.lua`)** | **ADAPTAR (no copiar)** | Verificar monitores reales con `hyprctl monitors all` y ajustar solo si el usuario lo pide. |
| **Teclado XKB (`~/.config/xkb/`)** | **Copiar idéntico** | Caps→Ctrl, ambos Shifts→Caps, `Right Alt + hjkl`→flechas Vim, `Right Alt + n/a/e/i/o/u/?/!`→español. |
| **Omarchy Shell (`shell.json`, `shell.toml`, `language`)** | **Copiar idéntico** | Barra `none`, reloj + `elsewhen` (La Paz, London, Dubai, Tokyo, LA), `dock visibility off`, `base-size = 10`, `es-MX`. |
| **Tema, Fuente, Iconos, Toggles** | **Aplicar idéntico** | `Tokyo Night` + instalar `dracula`, `JetBrainsMono Nerd Font`, iconos `Papercraft`, `fullscreen desktop on` (barra oculta + sin gaps), `window transparency opaque`. |
| **Wallpapers (`wallpapers/global/` + `wallpapers/aether/`)** | **Copiar idéntico + sincronizar** | 13 fondos globales (12 imágenes + 1 live `.mp4`) + 8 Aether + hook `30-global-backgrounds` + fondo activo `palette-1920x1080-1797401893712.png`. |
| **Terminales (`kitty`, `foot`, `alacritty`, `ghostty`)** | **Copiar idéntico** | Terminal por defecto: `kitty` (frosted glass `opacity 0.50` + blur + cursor trail + padding `0 4` + fuente `10`). |
| **Fastfetch + Starship + Bashrc + Git** | **Copiar idéntico** | Fastfetch usa `kitty-icat` con `~/.config/fastfetch/images/head.png`. Identidad Git (`user.name`/`user.email`) se configura aparte con `omarchy setup git`. |
| **LazyVim (`nvim`) + Tmux + Btop + Scripts (`bin/`)** | **Copiar idéntico** | Incluye hotreload de tema Omarchy, transparencia, Vault/Markdown/SQL/LSP y popups de Tmux (`Ctrl+b n` / `Ctrl+b t`). |
| **ZenNotes (`config.toml` + hook `20-zennotes-sync`)** | **Instalar + copiar** | Paquete AUR `zennotes-bin`; el hook sincroniza la paleta activa de Omarchy a ZenNotes automáticamente. |
| **Superwhisper (Dictado)** | **Instalar + ADAPTAR** | Usar `config/superwhisper/preferences.template.json` (español, `Ctrl+Alt+Space`, `useDefaultAudioDevice: true`) y NO el mic PCI de la laptop. |
| **Docker** | **PREGUNTAR** | En laptop está apagado por defecto (`dockon`/`dockoff`). Preguntar al usuario si quiere lo mismo en escritorio. |
| **Segundo Cerebro (`zen-vault`, `vault-brain`, `AGENTS.md`, MCPs)** | **Opcional (requiere SSH GitHub)** | Clonar repos privados si SSH está listo; rellenar hardware REAL del escritorio en `~/.agents/AGENTS.md`. |

---

## 2. Fase 0 — Inspección Previa de la PC de Escritorio

Antes de instalar, ejecuta un diagnóstico rápido para conocer la máquina destino:

```bash
echo "USER=$USER HOME=$HOME HOST=$(hostname)"
omarchy version
lspci | grep -iE 'vga|3d|display'
lscpu | grep -E 'Model name|CPU\(s\):' | head -n 3
free -h
hyprctl monitors all 2>/dev/null || true
```

Luego confirma brevemente con el usuario (en 1 mensaje corto) solo lo opcional:
1. ¿Instalar también apps extra como `zennotes-bin`, `superwhisper`, `dbeaver`, `steam`, `fievel`?
2. ¿Quiere conectar ya el Segundo Cerebro (`mopy1/zen-vault`, `mopy1/vault-brain`, `~/.agents/AGENTS.md` y MCPs) si ya tiene llave SSH de GitHub en esta PC?
3. ¿Docker bajo demanda (`dockon`/`dockoff`) como en la laptop o habilitado al inicio?

---

## 3. Fase 1 — Instalar Paquetes Base y Apps

Desde la raíz del repo (`dotfiles-tui`):

```bash
# Paquetes base + ZenNotes (AUR)
./install.sh --packages
```

Paquetes que instala `--packages`:
- Repos oficiales: `kitty`, `neovim`, `lazydocker`, `yazi`, `tree`, `openbsd-netcat`, `npm`
- AUR: `zennotes-bin`

### Apps curadas / opcionales (según lo que confirme el usuario)

```bash
# Agente de código por defecto (Antigravity CLI)
omarchy install agent agy        # o verificar si ya está instalado con: command -v agy

# Dictado Superwhisper (si el usuario lo quiere en la PC de escritorio)
omarchy default dictation superwhisper

# Opcionales que el usuario también usa en laptop:
omarchy pkg add dbeaver          # Cliente SQL gráfico
omarchy pkg add steam            # Gaming (revisar drivers Vulkan según GPU del escritorio: vulkan-radeon / nvidia-utils / vulkan-intel)
```

### Herramientas TUI opcionales en `~/.local/bin` (para Neovim)
Si el usuario quiere la previsualización Markdown `<leader>ml` (`leaf`) y SQL TUI `<leader>Dd` (`vi-sql`) dentro de Neovim:
- `leaf`: último release binario `leaf-linux-x86_64` de `RivoLink/leaf` en `~/.local/bin/leaf` (`chmod +x`).
- `vi-sql`: último release `vi-sql_Linux_x86_64.tar.gz` de `kopecmaciej/vi-sql` en `~/.local/bin/vi-sql` (`chmod +x`).
- `fievel` (control de mouse con teclado): si se instala el binario en `~/.local/bin/fievel`, copiar `config/fievel/fievel.config` a `~/.config/fievel/fievel.config` y `config/fievel/fievel.service` a `~/.config/systemd/user/fievel.service`, luego `systemctl --user enable --now fievel.service`.

---

## 4. Fase 2 — Aplicar Configuraciones, Wallpapers y Estado Omarchy

Ejecuta el instalador principal (es seguro e idempotente, hace backup `.bak.<timestamp>` de todo):

```bash
chmod +x ./install.sh
./install.sh --configs --wallpapers --omarchy-state --nvim-sync
```

> Puedes probar primero con `./install.sh --all --dry-run` si quieres inspeccionar exactamente qué copiará.

### Qué aplica exactamente este comando:
1. **`--configs`**:
   - `~/.local/bin/{omarchy-sync-global-backgrounds,tmux-nota-rapida,tmux-scratch-terminal}`
   - `~/.bashrc` y `~/.config/git/config`
   - `~/.config/omarchy/{shell.json,shell.toml,language}` y hooks `theme-set.d/{20-zennotes-sync,30-global-backgrounds}`
   - `~/.config/hypr/{bindings.lua,input.lua,looknfeel.lua}` (deja `monitors.lua` intacto)
   - `~/.config/xkb/` (reglas `evdev`, `types/vim_arrows`, `symbols/vim_arrows`, `symbols/spanish_ralt`)
   - `~/.config/kitty/kitty.conf`, `~/.config/foot/foot.ini`, `~/.config/alacritty/alacritty.toml`, `~/.config/ghostty/config`
   - `~/.config/starship.toml`, `~/.config/fastfetch/` (incluye `config.jsonc`, `fastfetch-emblem.png` e `images/head.png`)
   - `~/.config/nvim/` (LazyVim completo con hotreload de temas Omarchy y transparencia)
   - `~/.config/tmux/tmux.conf`, `~/.config/btop/btop.conf`, `~/.config/zennotes/config.toml`
2. **`--wallpapers`**:
   - Copia los **13 fondos globales** (12 imágenes + el live wallpaper `frog-lily-pad-river-live-wallpaper-wallsflow-com.mp4`) a `~/.config/omarchy/backgrounds/_global/`.
   - Copia los **8 fondos Aether** a `~/Wallpapers/Aether/`.
   - Ejecuta `omarchy-sync-global-backgrounds` para crear los symlinks en `~/.config/omarchy/backgrounds/<tema>/` para **todos** los temas de Omarchy (presentes y futuros vía hook `30-global-backgrounds`).
3. **`--omarchy-state`**:
   - Instala el tema adicional `dracula` (`https://github.com/catlee/omarchy-dracula-theme`).
   - Aplica idioma `es-MX`, fuente `JetBrainsMono Nerd Font`, iconos `Papercraft`, tamaño de texto `10`.
   - Configura `kitty` como terminal por defecto y `chrome` como navegador por defecto (si están instalados).
   - Aplica toggles visuales:
     - `omarchy dock visibility off`
     - `omarchy toggle fullscreen desktop on` (oculta barra superior + quita gaps/bordes)
     - `omarchy hyprland window transparency opaque` (ventanas opacas por defecto; Kitty mantiene su `background_opacity 0.50` + blur frosted glass)
   - Aplica el tema activo **`tokyo-night`** (dispara los hooks de ZenNotes y fondos globales).
   - Fija el fondo activo exacto: `~/.config/omarchy/backgrounds/_global/palette-1920x1080-1797401893712.png`.
   - Recarga Hyprland y revisa `hyprctl configerrors`.
4. **`--nvim-sync`**:
   - Ejecuta `nvim --headless "+Lazy! sync" +qa`.

---

## 5. Fase 3 — Ajustes Específicos para la PC de Escritorio

### 5.1 Monitores de Escritorio
Revisa los monitores reales de la PC de escritorio:
```bash
hyprctl monitors all
```
- Si la resolución, tasa de refresco (ej. 144Hz/165Hz) o escala necesita ajuste, usa comandos nativos de Omarchy (NO edites `monitors.lua` salvo que haga falta 10-bit/VRR/modos no listados):
  ```bash
  omarchy hyprland monitor resolution --monitor <NOMBRE> <ANCHO>x<ALTO>@<HZ>
  omarchy hyprland monitor scaling --monitor <NOMBRE> <ESCALA>
  ```

### 5.2 Superwhisper (Dictado)
Si Superwhisper está instalado en la PC de escritorio:
1. Aplica `config/superwhisper/settings.json` en `~/.config/superwhisper/settings/settings.json`.
2. Aplica los valores de `config/superwhisper/preferences.template.json` (idioma `es`, tono `balanced`, `toggleRecordingShortcut: "Ctrl+Alt+Space"`, `cancelRecordingShortcut: "Escape"`, `useDefaultAudioDevice: true`, `useDefaultInputDevice: true`) **sin sobrescribir credenciales ni forzar un micrófono de la laptop**.
3. Asegúrate de que el plugin `superwhisper-panel` exista en `~/.config/omarchy/plugins/superwhisper-panel` (si Superwhisper NO está instalado, quita `{"id": "superwhisper.panel"}` de `bar.layout.tray` en `~/.config/omarchy/shell.json`).
4. Recuerda que `bindings.lua` ya remapea push-to-talk a **Ctrl Derecho** (`CTRL + Control_R`) para dejar **Alt Derecho** libre para flechas Vim y acentos en español.

### 5.3 Identidad Git y Default Agent
- Configurar identidad Git (sin commitear datos personales en el repo):
  ```bash
  omarchy setup git
  ```
- Si Antigravity (`agy`) está instalado y quieres dejarlo como default agent sin lanzarlo ahora:
  ```bash
  mkdir -p "$HOME/.config/omarchy/defaults"
  printf 'agy\n' > "$HOME/.config/omarchy/defaults/agent"
  ```

### 5.4 Docker (si está instalado)
- Si el usuario pidió Docker bajo demanda igual que en la laptop:
  ```bash
  sudo systemctl disable --now docker.service docker.socket containerd.service
  ```
  (Las funciones `dockon`, `dockoff` y `dockstatus` ya quedan disponibles en `~/.bashrc`).

### 5.5 ZenNotes Sync
Si `zennotes-bin` fue instalado, ejecuta el hook una vez para generar el tema `custom-omarchy` dentro de `~/.config/zennotes/themes/omarchy/`:
```bash
"$HOME/.config/omarchy/hooks/theme-set.d/20-zennotes-sync" tokyo-night
```

---

## 6. Fase 4 — Opcional: Segundo Cerebro, Reglas Globales y MCPs

Ejecutar **solo si el usuario tiene acceso SSH a GitHub** en la PC de escritorio (`ssh -T git@github.com`):

1. **Clonar Vault y Vault-Brain:**
   ```bash
   mkdir -p "$HOME/Documents" "$HOME/Projects"
   git clone git@github.com:mopy1/zen-vault.git "$HOME/Documents/zen-vault"
   git clone git@github.com:mopy1/vault-brain.git "$HOME/Projects/vault-brain"
   ```
   Luego inicializar el entorno Python de `vault-brain` (revisar `README.md` de `vault-brain`, típicamente `uv venv` + dependencias + `vault-sync`).

2. **Instalar `~/.agents/AGENTS.md` adaptado al hardware del escritorio:**
   - Parte de `config/agents/AGENTS.md.template`.
   - Reemplaza `__HOME__` por el `$HOME` real del usuario.
   - Reemplaza `<COMPLETAR_CON_HARDWARE_DE_ESTA_PC ...>` por el hardware real detectado en la Fase 0 (CPU, GPU, RAM, disco, monitores).
   - Verifica que los enlaces de Omarchy (`~/.config/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.gemini/config/AGENTS.md`) apunten a `~/.agents/AGENTS.md`.

3. **Configurar MCPs (Antigravity / Claude Code):**
   - Usa `config/agents/mcp-servers.template.json` reemplazando `__HOME__` por el `$HOME` real.
   - Registra `vault-brain`, `context7`, `shadcn`, `spartan-ui`, `better-icons`, `design-systems` en la configuración MCP del agente instalado.

---

## 7. Fase 5 — Verificación Obligatoria (Checklist Final)

Ejecuta TODOS estos comandos y repórtale al usuario el resultado antes de dar la migración por terminada:

```bash
echo "=== 1. Hyprland ==="
hyprctl reload && hyprctl configerrors

echo "=== 2. Tema, Fuente, Iconos, Idioma ==="
echo "Theme: $(omarchy theme current)"
echo "Font:  $(omarchy font current)"
echo "Icons: $(omarchy icons current)"
echo "Lang:  $(cat ~/.config/omarchy/language)"

echo "=== 3. Fondo activo y sincronización global ==="
readlink -f ~/.local/state/omarchy/current/background
ls ~/.config/omarchy/backgrounds/_global | wc -l
ls ~/.config/omarchy/backgrounds/tokyo-night | wc -l

echo "=== 4. Terminal por defecto y shell ==="
cat ~/.config/xdg-terminals.list
omarchy restart shell
omarchy restart terminal

echo "=== 5. Toggles activos ==="
ls -la ~/.local/state/omarchy/toggles/ ~/.local/state/omarchy/toggles/hypr/
```

### Criterios de Éxito (Done):
- [ ] `hyprctl configerrors` devuelve salida vacía.
- [ ] `Theme` = `Tokyo Night`, `Font` = `JetBrainsMono Nerd Font`, `Icons` = `Papercraft`, `Lang` = `es-MX`.
- [ ] Hay **13** fondos en `~/.config/omarchy/backgrounds/_global/` y están enlazados en `~/.config/omarchy/backgrounds/tokyo-night/` (y demás temas).
- [ ] El fondo activo apunta a `palette-1920x1080-1797401893712.png`.
- [ ] `kitty` es la terminal por defecto, con transparencia frosted glass + cursor trail + `fastfetch` renderizando la imagen `head.png`.
- [ ] Teclado XKB funciona: `Caps Lock` = Ctrl, `Ambos Shifts` = Caps Lock, `Alt Derecho + h/j/k/l` = flechas, `Alt Derecho + n/a/e/i/o/u` = `ñ á é í ó ú`.
- [ ] Atajos Hyprland funcionan: `ALT + SHIFT + H/J/K/L`, `ALT + SHIFT + 1..0`, `SUPER + SHIFT + O` (ZenNotes).
- [ ] `tmux` abre popups con `Ctrl+b n` (nota rápida) y `Ctrl+b t` (terminal flotante), y `nvim` abre limpio con LazyVim y tema sincronizado con Omarchy.
