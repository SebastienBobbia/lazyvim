return {
  "akinsho/toggleterm.nvim",
  version = "*",
  opts = function()
    -- Load default terminal config inside opts to avoid spec-parse-time execution
    local terminal_config = require("config.terminal")
    local local_config = {}
    local has_local_config, local_overrides = pcall(require, "config.local")
    if has_local_config and local_overrides.terminal then
      local_config = local_overrides.terminal
    end
    -- Merge local config with defaults (local takes precedence)
    return vim.tbl_extend("force", terminal_config, local_config)
  end,
}
