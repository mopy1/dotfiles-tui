# Agent Instructions — Omarchy Dotfiles (`mopy1/dotfiles-tui`)

If you are an AI agent asked to **install, migrate, or replicate** this environment onto another Omarchy Linux machine (for example, the user's freshly installed desktop PC):

1. **Read [`AI_INSTALL.md`](AI_INSTALL.md) completely before making any changes.**
2. **Read the system's `omarchy` skill** (`/usr/share/omarchy/default/agents/skills/omarchy/SKILL.md` or `~/.agents/skills/omarchy/SKILL.md`) before touching `~/.config/hypr/` or `~/.config/omarchy/`.
3. **Never edit `/usr/share/omarchy/`** and **never overwrite the target machine's monitor/GPU/audio hardware configuration** with laptop-specific values.
4. Use `./install.sh` (supports `--dry-run`, `--packages`, `--configs`, `--wallpapers`, `--omarchy-state`, `--nvim-sync`, `--all`, `--full`) and follow the verification checklist in `AI_INSTALL.md` Section 7.
5. Never commit personal secrets, credentials, API keys, or hardware-specific device IDs back into this public repository.
