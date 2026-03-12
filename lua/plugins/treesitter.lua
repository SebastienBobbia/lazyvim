-- lua/plugins/treesitter.lua
-- Treesitter plugin spec for lazy.nvim

local M = {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate", -- no tree-sitter CLI needed
  event = { "BufReadPost", "BufNewFile" }, -- load when editing files
  config = function()
    -- Protect against first-start when plugin isn't installed yet
    local ok, configs = pcall(require, "nvim-treesitter.configs")
    if not ok then
      -- Optional: small warning once, then bail out gracefully
      vim.schedule(function()
        vim.notify("nvim-treesitter.configs not found (run :Lazy sync)", vim.log.levels.WARN)
      end)
      return
    end

    configs.setup({
      -- parsers you actually care about; adjust if needed
      ensure_installed = {
        "lua",
        "vim",
        "vimdoc",
        "query",
        "c",
        "cpp",
        "c_sharp",
        "javascript",
        "html",
        "css",
        "json",
        "sql",
        "bash",
        "regex",
      },

      sync_install = false, -- async install
      auto_install = true, -- auto-install when entering a buffer (if parser exists)

      highlight = {
        enable = true,
        additional_vim_regex_highlighting = false,
      },

      indent = {
        enable = true,
      },
    })
  end,
}

return M
