-- lua/snippet_diff.lua
-- Compare two snippets grabbed from a register

local M = {}

local state = {
  first = nil,
}

--- Capture or diff using the given register (string, e.g. "s")
---@param reg string
function M.capture_or_diff_from_reg(reg)
  local text = vim.fn.getreg(reg)
  if text == nil or text == "" then
    vim.notify("Snippet diff: empty selection/register", vim.log.levels.WARN)
    return
  end

  -- Normalize line endings
  text = text:gsub("\r\n", "\n")

  if not state.first then
    state.first = text
    vim.notify(
      "Snippet diff: first snippet captured. Select second snippet and press <leader>df again.",
      vim.log.levels.INFO
    )
    return
  end

  local first = state.first
  state.first = nil

  -- Open a new tab with two scratch buffers in diff mode
  vim.cmd("tabnew")
  local buf1 = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_option(buf1, "buftype", "nofile")
  vim.api.nvim_buf_set_option(buf1, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf1, "swapfile", false)
  vim.api.nvim_buf_set_lines(buf1, 0, -1, false, vim.split(first, "\n", { plain = true }))
  vim.cmd("diffthis")

  vim.cmd("vnew")
  local buf2 = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_option(buf2, "buftype", "nofile")
  vim.api.nvim_buf_set_option(buf2, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf2, "swapfile", false)
  vim.api.nvim_buf_set_lines(buf2, 0, -1, false, vim.split(text, "\n", { plain = true }))
  vim.cmd("diffthis")

  vim.notify("Snippet diff opened in new tab. Use :tabclose when done.", vim.log.levels.INFO)
end

return M
