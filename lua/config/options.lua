-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
--vim.opt.ignorecase = true   -- case-insensitive by default
vim.opt.smartcase = true -- but case-sensitive if search contains uppercase

-- Display list character : tab trail eol ...
vim.opt.list = true
vim.opt.listchars = {
  tab = "→ ", -- arrow for tabs (the space after improves alignment)
  trail = "•", -- bullet for trailing spaces
  eol = "↴", -- end-of-line symbol
  extends = "⟩", -- right overflow
  precedes = "⟨", -- left overflow
}

vim.opt.expandtab = false -- use real tabs instead of spaces
vim.opt.tabstop = 4 -- show a tab as 4 columns
vim.opt.shiftwidth = 4 -- how many columns to indent with >> or <<

-- Optimization for non utf-8 file like Visual Foxpro one
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"
vim.opt.fileencodings = { "ucs-bom", "utf-8", "cp1252", "latin1" }
vim.env.BAT_OPTS = "--encoding=latin1" -- best effort for cp1252 files

-- Recognize .subfox as FoxPro
vim.filetype.add({
  extension = {
    subfox = "foxpro",
  },
})
