-- lua/plugins/treesitter.lua
-- Treesitter plugin spec for lazy.nvim (new rewrite API, requires nvim 0.11+)

return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  lazy = false, -- new rewrite does not support lazy-loading
  config = function()
    local parsers = {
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
    }

    -- Install parsers (no-op if already installed)
    require("nvim-treesitter").install(parsers)

    -- Enable treesitter highlighting and indentation per filetype
    vim.api.nvim_create_autocmd("FileType", {
      pattern = parsers,
      callback = function()
        vim.treesitter.start()
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
