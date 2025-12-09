-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- local function map(mode, lhs, rhs)
--   vim.keymap.set(mode, lhs, rhs, { silent = true })
-- end
local map = vim.keymap.set -- …

-- Snippet diff: compare two visual selections
-- In visual mode: yank selection to register 's' then call the helper
map(
  "x",
  "<leader>df",
  "\"sy<ESC><CMD>lua require('snippet_diff').capture_or_diff_from_reg('s')<CR>",
  { desc = "Diff custom" }
)
