-- smart-splits.nvim — seamless navigation between Neovim splits and WezTerm panes
-- https://github.com/mrjones2014/smart-splits.nvim
--
-- IMPORTANT: lazy = false is required so the plugin sets the IS_NVIM user var in
-- WezTerm immediately on startup. Lazy-loading would prevent WezTerm from detecting
-- that the active pane is Neovim, breaking transparent navigation.
--
-- Keybindings (mirror WezTerm config):
--   ALT+SHIFT+Arrow  → navigate between splits / panes
--   CTRL+SHIFT+Arrow → resize splits / panes

return {
  {
    'mrjones2014/smart-splits.nvim',
    lazy = false,
    config = function()
      require('smart-splits').setup({})

      -- Navigation between splits (ALT+SHIFT+Arrow)
      vim.keymap.set('n', '<A-S-Left>',  require('smart-splits').move_cursor_left,  { desc = 'Move to left split' })
      vim.keymap.set('n', '<A-S-Down>',  require('smart-splits').move_cursor_down,  { desc = 'Move to lower split' })
      vim.keymap.set('n', '<A-S-Up>',    require('smart-splits').move_cursor_up,    { desc = 'Move to upper split' })
      vim.keymap.set('n', '<A-S-Right>', require('smart-splits').move_cursor_right, { desc = 'Move to right split' })

      -- Resize splits (CTRL+SHIFT+Arrow)
      vim.keymap.set('n', '<C-S-Left>',  require('smart-splits').resize_left,       { desc = 'Resize split left' })
      vim.keymap.set('n', '<C-S-Down>',  require('smart-splits').resize_down,       { desc = 'Resize split down' })
      vim.keymap.set('n', '<C-S-Up>',    require('smart-splits').resize_up,         { desc = 'Resize split up' })
      vim.keymap.set('n', '<C-S-Right>', require('smart-splits').resize_right,      { desc = 'Resize split right' })
    end,
  },
}
