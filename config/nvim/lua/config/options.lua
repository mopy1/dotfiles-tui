-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.number = true
vim.opt.relativenumber = true
vim.g.autoformat = true
vim.opt.spell = false
vim.g.lazyvim_inlay_hints = false

-- Clean Mode por defecto: pantalla limpia sin barra inferior ni distracciones
vim.g.clean_mode = true
vim.opt.laststatus = 0
vim.opt.showtabline = 0
vim.opt.ruler = false
vim.opt.showcmd = false
vim.opt.cmdheight = 0
vim.opt.statusline = "%#Normal# "

-- Detectar Vault (.git / .obsidian / 00_Sistema) como raíz prioritaria para que <leader>e se mantenga dentro del Vault
vim.g.root_spec = { { ".git", ".obsidian", "00_Sistema" }, "lsp", { "lua" }, "cwd" }

-- Ajuste de línea global
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
