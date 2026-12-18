return {
  -- 1. Desactivar markdownlint / autocompletado emergente / IA en Markdown
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        markdown = {},
      },
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      enabled = function()
        return not vim.tbl_contains({ "markdown" }, vim.bo.filetype)
          and vim.bo.buftype ~= "prompt"
          and vim.b.completion ~= false
      end,
      sources = {
        per_filetype = {
          markdown = {},
        },
      },
    },
  },
  {
    "supermaven-inc/supermaven-nvim",
    optional = true,
    opts = function(_, opts)
      opts.ignore_filetypes = opts.ignore_filetypes or {}
      opts.ignore_filetypes["markdown"] = true
      table.insert(opts.ignore_filetypes, "markdown")
    end,
  },

  -- 2. Renderizado visual enriquecido para Markdown (adaptado a temas claros y oscuros de Omarchy)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    enabled = true,
    opts = {
      heading = {
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        width = "full",
        left_pad = 0,
        right_pad = 0,
      },
      code = {
        sign = true,
        width = "block",
        right_pad = 1,
        border = "thin",
      },
      bullet = {
        icons = { "●", "○", "◆", "◇" },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰄲 " },
      },
      pipe_table = {
        preset = "none",
        style = "full",
      },
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle Render Markdown" },
      {
        "<leader>ml",
        function()
          if vim.fn.executable("leaf") == 0 then
            Snacks.notify.warn("leaf no está instalado todavía")
            return
          end
          local file = vim.fn.expand("%:p")
          if file == "" or vim.bo.filetype ~= "markdown" then
            Snacks.notify.warn("Abre o guarda un archivo Markdown primero")
            return
          end
          vim.cmd("write")
          Snacks.terminal({ "leaf", file }, {
            win = {
              style = "lazygit",
              width = 0,
              height = 0,
              border = "none",
            },
          })
        end,
        desc = "Abrir con Leaf (pantalla completa)",
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)

      local set_headings = function()
        local headings = vim.o.background == "light"
            and {
              { fg = "#1d4ed8", bg = "NONE" },
              { fg = "#b45309", bg = "NONE" },
              { fg = "#15803d", bg = "NONE" },
              { fg = "#0f766e", bg = "NONE" },
              { fg = "#6d28d9", bg = "NONE" },
              { fg = "#7e22ce", bg = "NONE" },
            }
          or {
            { fg = "#7aa2f7", bg = "#24293b" },
            { fg = "#e0af68", bg = "#2e2a2d" },
            { fg = "#9ece6a", bg = "#272d2d" },
            { fg = "#1abc9c", bg = "#1a2b32" },
            { fg = "#bb9af7", bg = "#2a283b" },
            { fg = "#9d7cd8", bg = "#272538" },
          }

        for i, h in ipairs(headings) do
          vim.api.nvim_set_hl(0, "RenderMarkdownH" .. i, { fg = h.fg, bold = true })
          vim.api.nvim_set_hl(0, "RenderMarkdownH" .. i .. "Bg", { bg = h.bg })
          vim.api.nvim_set_hl(0, "@markup.heading." .. i, { fg = h.fg, bold = true })
          vim.api.nvim_set_hl(0, "@markup.heading." .. i .. ".markdown", { fg = h.fg, bold = true })
          vim.api.nvim_set_hl(0, "markdownH" .. i, { fg = h.fg, bold = true })
        end
      end

      set_headings()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("RenderMarkdownCustomHeadingColors", { clear = true }),
        callback = set_headings,
      })
    end,
  },

  -- 3. Previsualización en vivo en el navegador
  {
    "iamcco/markdown-preview.nvim",
  },
}
