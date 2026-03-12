-- Default terminal configuration
-- This file contains the default settings for toggleterm
-- Environment-specific overrides can be defined in lua/config/local.lua

return {
  open_mapping = [[<leader>t]],
  direction = "horizontal",
  size = function(term)
    return math.floor(vim.o.lines * 0.15)
  end,
  -- No shell specified by default - uses system default
}
