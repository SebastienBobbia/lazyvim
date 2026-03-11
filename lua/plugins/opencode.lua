return {
  {
    "nickjvandyke/opencode.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    config = function()
      require("opencode").setup({
        position = "float",
        width = 0.4,
      })
    end,
    keys = {
      {
        "<C-o>",
        function()
          require("opencode").toggle()
        end,
        mode = { "n", "v" },
        desc = "Toggle OpenCode",
      },
      {
        "<C-a>",
        function()
          require("opencode").ask()
        end,
        mode = { "n", "v" },
        desc = "Ask OpenCode",
      },
    },
  },
}
