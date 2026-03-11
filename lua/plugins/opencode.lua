return {
  {
    "nickjvandyke/opencode.nvim",
    version = "*",
    dependencies = {
      {
        "folke/snacks.nvim",
        optional = true,
        opts = {
          input = {},
        },
      },
    },
    config = function()
      local opencode_cmd = "opencode --port"

      ---@type snacks.terminal.Opts
      local snacks_terminal_opts = {
        win = {
          position = "left",
          width = 0.35,
          enter = false,
          on_win = function(win)
            require("opencode.terminal").setup(win.win)
          end,
        },
      }

      ---@type opencode.Opts
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(opencode_cmd, snacks_terminal_opts)
          end,
          stop = function()
            require("snacks.terminal").get(opencode_cmd, snacks_terminal_opts):close()
          end,
          toggle = function()
            require("snacks.terminal").toggle(opencode_cmd, snacks_terminal_opts)
          end,
        },
      }

      vim.o.autoread = true

      vim.keymap.set({ "n", "t" }, "<C-o>", function()
        require("opencode").toggle()
      end, { desc = "Toggle OpenCode" })

      vim.keymap.set({ "n", "x" }, "<C-a>", function()
        require("opencode").ask("@this: ", { submit = true })
      end, { desc = "Ask OpenCode" })

      -- Remapper + et - pour compenser C-a et C-x
      vim.keymap.set("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
    end,
  },
}
