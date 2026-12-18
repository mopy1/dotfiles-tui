-- Let the status line show the terminal background, like the rest of the
-- editor, and keep lualine + bufferline hidden while Clean Mode is active (<leader>z toggles it).
return {
	{
		"nvim-lualine/lualine.nvim",
		init = function()
			vim.g.lualine_laststatus = 3
			if vim.g.clean_mode ~= false then
				vim.o.laststatus = 0
				vim.o.statusline = "%#Normal# "
			elseif vim.fn.argc(-1) > 0 then
				vim.o.statusline = " "
			else
				vim.o.laststatus = 0
			end
		end,
		opts = function(_, opts)
			opts.options = opts.options or {}
			opts.options.globalstatus = true
			opts.options.theme = function()
				local theme = require("lualine.utils.loader").load_theme("auto")
				for _, mode in pairs(theme) do
					for _, section in ipairs({ "b", "c" }) do
						if mode[section] then
							mode[section].bg = "None"
						end
					end
				end
				return theme
			end
		end,
		config = function(_, opts)
			require("lualine").setup(opts)
			if vim.g.clean_mode ~= false then
				require("config.clean_mode").apply_clean()
			end
		end,
	},
	{
		"akinsho/bufferline.nvim",
		config = function(_, opts)
			require("bufferline").setup(opts)
			local orig_bufferline = _G.nvim_bufferline
			if type(orig_bufferline) == "function" then
				_G.nvim_bufferline = function(...)
					if vim.g.clean_mode ~= false then
						if vim.o.showtabline ~= 0 then
							vim.o.showtabline = 0
						end
						return ""
					end
					return orig_bufferline(...)
				end
			end

			vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete" }, {
				callback = function()
					vim.schedule(function()
						if vim.g.clean_mode ~= false then
							if vim.o.showtabline ~= 0 then
								vim.o.showtabline = 0
							end
							return
						end
						pcall(_G.nvim_bufferline)
					end)
				end,
			})

			if vim.g.clean_mode ~= false then
				vim.o.showtabline = 0
			end
		end,
	},
}
