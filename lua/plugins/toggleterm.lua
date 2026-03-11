return {
  "akinsho/toggleterm.nvim",
  version = "*",
  opts = {
    open_mapping = [[<C-t>]],
    direction = "horizontal",
    size = function(term)
      return math.floor(vim.o.lines * 0.1)
    end,
    shell = "powershell.exe",
  },
}
