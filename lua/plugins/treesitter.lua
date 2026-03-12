-- lua/plugins/treesitter.lua
-- Only add parsers not already in LazyVim's defaults.
-- LazyVim handles highlight, indent, folding, lazy-loading, and build automatically.

return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = {
      "c",
      "cpp",
      "c_sharp",
      "css",
      "sql",
    },
  },
}
