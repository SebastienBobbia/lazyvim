-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Fix: when neo-tree is toggled while opencode (snacks terminal) is open on the left,
-- nvim reorganizes splits and the opencode window loses its full height.
-- Solution: after any layout change, restore the snacks terminal window to full editor height.
vim.api.nvim_create_autocmd({ "WinEnter", "WinClosed" }, {
  group = vim.api.nvim_create_augroup("opencode_fix_height", { clear = true }),
  callback = function()
    vim.schedule(function()
      local editor_height = vim.o.lines - vim.o.cmdheight - 1
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_is_valid(win) then
          local buf = vim.api.nvim_win_get_buf(win)
          local ok, bt = pcall(vim.api.nvim_buf_get_option, buf, "buftype")
          local ok2, ft = pcall(vim.api.nvim_buf_get_option, buf, "filetype")
          if ok and ok2 and bt == "terminal" and ft == "snacks_terminal" then
            local current_height = vim.api.nvim_win_get_height(win)
            if current_height < editor_height - 2 then
              pcall(vim.api.nvim_win_set_height, win, editor_height)
            end
          end
        end
      end
    end)
  end,
})
