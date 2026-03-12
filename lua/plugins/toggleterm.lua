-- Load default terminal config
local terminal_config = require("config.terminal")

-- Try to load local environment-specific overrides
local local_config = {}
local has_local_config, local_overrides = pcall(require, "config.local")
if has_local_config and local_overrides.terminal then
  local_config = local_overrides.terminal
end

-- Merge local config with defaults (local takes precedence)
local opts = vim.tbl_extend("force", terminal_config, local_config)

return {
  "akinsho/toggleterm.nvim",
  version = "*",
  opts = opts,
}
