-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Fix: quand neotree toggle alors qu'opencode est ouvert, la fenêtre opencode
-- se retrouve à moitié-hauteur. On force sa hauteur à 100% après chaque WinResized.
vim.api.nvim_create_autocmd("WinResized", {
  group = vim.api.nvim_create_augroup("opencode_fix_height", { clear = true }),
  callback = function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_is_valid(win) then
        local buf = vim.api.nvim_win_get_buf(win)
        local bt = vim.bo[buf].buftype
        local ft = vim.bo[buf].filetype
        -- snacks terminal = buftype "terminal", filetype "snacks_terminal"
        if bt == "terminal" and ft == "snacks_terminal" then
          local win_height = vim.api.nvim_win_get_height(win)
          local editor_height = vim.o.lines - vim.o.cmdheight - 1
          if win_height < editor_height * 0.9 then
            vim.api.nvim_win_set_height(win, editor_height)
          end
        end
      end
    end
  end,
})
