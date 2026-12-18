-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

-- Navegación integrada entre Tmux y Neovim (Ctrl + h/j/k/l)
vim.keymap.set("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Mover izquierda (Tmux/Nvim)" })
vim.keymap.set("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Mover abajo (Tmux/Nvim)" })
vim.keymap.set("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Mover arriba (Tmux/Nvim)" })
vim.keymap.set("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Mover derecha (Tmux/Nvim)" })

-- Salir rápido de modo insertar o visual
vim.keymap.set("i", "jk", "<Esc>", { desc = "Salir de modo insertar (Esc)" })
vim.keymap.set("v", "jk", "<Esc>", { desc = "Salir de modo visual (Esc)" })

-- Movimiento rápido con Alt izquierdo + h/j/k/l
vim.keymap.set({ "n", "v" }, "<M-j>", "5j", { desc = "Bajar 5 líneas rápido" })
vim.keymap.set({ "n", "v" }, "<M-k>", "5k", { desc = "Subir 5 líneas rápido" })
vim.keymap.set({ "n", "v" }, "<M-h>", "b", { desc = "Ir al inicio de la palabra" })
vim.keymap.set({ "n", "v" }, "<M-l>", "e", { desc = "Ir al final de la palabra" })

-- Clean Mode: Pantalla limpia sin barra inferior ni distracciones (activo por defecto)
local clean_mode = require("config.clean_mode")
clean_mode.setup()
vim.keymap.set("n", "<leader>z", clean_mode.toggle, { desc = "Alternar Clean Mode (Espacio + z)" })

-- Ctrl+Space (en terminal/tmux llega como <C-@> / <Nul>): evitar el comportamiento nativo
-- de Vim (i_CTRL-@ que repite lo último escrito y sale de Insert) y abrir blink.cmp siempre
for _, lhs in ipairs({ "<C-Space>", "<C-@>", "<Nul>" }) do
  vim.keymap.set("i", lhs, function()
    local ok, blink = pcall(require, "blink.cmp")
    if ok then
      local ok_cfg, cfg = pcall(require, "blink.cmp.config")
      if not ok_cfg or (type(cfg.enabled) == "function" and cfg.enabled()) or cfg.enabled == true then
        blink.show()
      end
    end
  end, { desc = "Mostrar autocompletado (blink.cmp)" })
end
