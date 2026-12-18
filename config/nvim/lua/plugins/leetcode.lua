local leet_arg = "leetcode.nvim"

return {
  "kawre/leetcode.nvim",
  lazy = leet_arg ~= vim.fn.argv(0, -1),
  cmd = "Leet",
  dependencies = {
    "folke/snacks.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
  },
  opts = {
    arg = leet_arg,
    lang = "javascript",
    storage = {
      home = vim.fn.expand("~/Projects/leetcode"),
      cache = vim.fn.stdpath("cache") .. "/leetcode",
    },
    picker = {
      provider = "snacks-picker",
    },
  },
}
