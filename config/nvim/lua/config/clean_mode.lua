local M = {}

local augroup = vim.api.nvim_create_augroup("CleanModeGroup", { clear = true })
local applying = false
local initialized = false

local DASHBOARD_FTS = {
  snacks_dashboard = true,
  dashboard = true,
  alpha = true,
  ministarter = true,
}

local function is_normal_win(win)
  if not vim.api.nvim_win_is_valid(win) then
    return false
  end
  local cfg = vim.api.nvim_win_get_config(win)
  return (cfg.relative or "") == ""
end

local function is_dashboard_buf(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  return DASHBOARD_FTS[vim.bo[buf].filetype] == true
end

function M.is_active()
  return vim.g.clean_mode ~= false
end

function M.apply_clean()
  if applying then
    return
  end
  applying = true

  local ok, err = pcall(function()
    local lualine = package.loaded["lualine"]
    if lualine then
      pcall(lualine.hide, { unhide = false })
    end

    vim.o.laststatus = 0
    vim.o.showtabline = 0
    vim.o.ruler = false
    vim.o.showcmd = false
    vim.o.cmdheight = 0
    vim.o.statusline = "%#Normal# "

    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if is_normal_win(win) then
        pcall(function()
          vim.wo[win].statusline = "%#Normal# "
        end)
      end
    end
  end)

  applying = false
  if not ok then
    vim.notify("Clean mode error: " .. tostring(err), vim.log.levels.WARN)
  end
end

function M.apply_default()
  if applying then
    return
  end
  applying = true

  local ok, err = pcall(function()
    local on_dashboard = is_dashboard_buf()
    local ok_lualine, lualine = pcall(require, "lualine")

    vim.o.ruler = true
    vim.o.showcmd = true
    vim.o.cmdheight = 0

    if on_dashboard then
      vim.o.laststatus = 0
      vim.o.showtabline = 0
    else
      vim.o.laststatus = 3
      vim.o.statusline = ""

      for _, win in ipairs(vim.api.nvim_list_wins()) do
        if is_normal_win(win) then
          pcall(function()
            vim.wo[win].statusline = ""
          end)
        end
      end
    end

    if ok_lualine then
      pcall(lualine.hide, { unhide = true })
      if on_dashboard then
        vim.o.laststatus = 0
      else
        vim.o.laststatus = 3
        pcall(lualine.refresh, { place = { "statusline" }, scope = "all", force = true })
      end
    end

    if not on_dashboard then
      if type(_G.nvim_bufferline) == "function" then
        pcall(_G.nvim_bufferline)
      else
        local bufs = vim.fn.getbufinfo({ buflisted = 1 })
        vim.o.showtabline = (#bufs > 1) and 2 or 0
      end
    end
  end)

  applying = false
  if not ok then
    vim.notify("Default mode error: " .. tostring(err), vim.log.levels.WARN)
  end
end

function M.toggle()
  vim.g.clean_mode = not M.is_active()

  if M.is_active() then
    M.apply_clean()
    vim.notify("Clean mode", vim.log.levels.INFO)
  else
    M.apply_default()
    vim.notify("Default mode", vim.log.levels.INFO)
  end
end

function M.setup()
  if initialized then
    return
  end
  initialized = true

  if vim.g.clean_mode == nil then
    vim.g.clean_mode = true
  end

  vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
    group = augroup,
    callback = function()
      if applying then
        return
      end
      if M.is_active() then
        local win = vim.api.nvim_get_current_win()
        if is_normal_win(win) and vim.wo[win].statusline ~= "%#Normal# " then
          vim.wo[win].statusline = "%#Normal# "
        end
        if vim.o.laststatus ~= 0 or vim.o.showtabline ~= 0 then
          M.apply_clean()
        end
      elseif not is_dashboard_buf() and vim.o.laststatus == 0 then
        -- Si se activó Default mode desde el dashboard, restaurar al abrir un archivo
        M.apply_default()
      end
    end,
  })

  vim.api.nvim_create_autocmd("OptionSet", {
    group = augroup,
    pattern = { "laststatus", "showtabline" },
    callback = function()
      if applying or not M.is_active() then
        return
      end
      if vim.o.laststatus ~= 0 or vim.o.showtabline ~= 0 then
        vim.schedule(function()
          if M.is_active() then
            M.apply_clean()
          end
        end)
      end
    end,
  })

  vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
    group = augroup,
    callback = function()
      if M.is_active() then
        vim.schedule(M.apply_clean)
      end
    end,
  })

  vim.api.nvim_create_autocmd("OptionSet", {
    group = augroup,
    pattern = "background",
    callback = function()
      if M.is_active() then
        vim.schedule(M.apply_clean)
      end
    end,
  })

  if M.is_active() then
    M.apply_clean()
    vim.schedule(function()
      if M.is_active() then
        M.apply_clean()
      end
    end)
  end
end

return M
