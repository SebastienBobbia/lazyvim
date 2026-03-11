return {
  {
    "anomalyco/opencode.nvim",
    opts = function()
      local snacks_terminal_opts = {
        win = {
          position = "float",
          width = 0.4, -- 40% de l'écran
          enter = false,
          on_win = function(win)
            require("opencode.terminal").setup(win.win)
          end,
        },
      }
      return {
        snacks = snacks_terminal_opts,
      }
    end,
  },
}
