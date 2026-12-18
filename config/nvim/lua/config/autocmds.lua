-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- Desactivar spellcheck automático de LazyVim en markdown/texto
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")

-- Edición limpia en Markdown/texto (sin diagnósticos de linter ni conceal forzado)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.diagnostic.enable(false, { bufnr = 0 })
    vim.b.completion = false
    vim.b.autoformat = false
    vim.opt_local.conceallevel = 0
  end,
})

-- Mantener el CWD fijado dentro del Vault al abrir cualquier nota de zen-vault
local VAULT_DIR = vim.fn.expand("~/Documents/zen-vault")
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("VaultRootLock", { clear = true }),
  callback = function()
    local bufpath = vim.fn.expand("%:p")
    if bufpath == VAULT_DIR or bufpath:sub(1, #VAULT_DIR + 1) == VAULT_DIR .. "/" then
      local cwd = vim.fn.getcwd()
      if cwd ~= VAULT_DIR and cwd:sub(1, #VAULT_DIR + 1) ~= VAULT_DIR .. "/" then
        vim.cmd.cd(VAULT_DIR)
      end
    end
  end,
})

-- Cambiar CWD una sola vez al abrir Neovim pasando una carpeta como argumento (sin interferir con hot-reload)
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local arg = vim.fn.argv(0)
    if arg and arg ~= "" and vim.fn.isdirectory(arg) == 1 then
      vim.fn.chdir(arg)
    end
  end,
})
