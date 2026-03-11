return {
  "NickvanDyke/opencode.nvim",
  dependencies = {
    {
      "folke/snacks.nvim",
      opts = {
        input = {},
        picker = {},
        terminal = {},
      },
    },
  },
  opts = function()
    local snacks_terminal_opts = {
      position = "left",
      width = 0.35,
      enter = false,
      on_win = function(self)
        opencode.terminal(self.win)
      end,
    }

    vim.g.opencode_opts = {
      server = {
        start = function(cmd)
          Snacks.terminal.open(cmd, snacks_terminal_opts)
        end,
        stop = function()
          Snacks.terminal.open(nil, snacks_terminal_opts)
        end,
        toggle = function(cmd)
          Snacks.terminal.toggle(cmd, snacks_terminal_opts)
        end,
      },
    }

    vim.o.autoread = true
  end,
  keys = {
    {
      "<C-o>",
      function()
        opencode.toggle()
      end,
      desc = "Toggle opencode",
      mode = { "n", "t" },
    },
    {
      "<C-a>",
      function()
        opencode.ask("@this: ", { submit = true })
      end,
      desc = "Ask opencode",
      mode = { "n", "v" },
    },
    {
      "<C-x>",
      function()
        opencode.select()
      end,
      desc = "Select opencode",
      mode = { "t" },
    },
    {
      "go",
      function()
        opencode.operator()
      end,
      desc = "Opencode operator",
      mode = { "n" },
    },
    {
      "goo",
      function()
        opencode.operator()
      end,
      desc = "Opencode operator line",
      mode = { "n" },
    },
    {
      "<S-C-u>",
      function()
        opencode.scroll(-5)
      end,
      desc = "Scroll opencode up",
      mode = { "n", "v" },
    },
    {
      "<S-C-d>",
      function()
        opencode.scroll(5)
      end,
      desc = "Scroll opencode down",
      mode = { "n", "v" },
    },
  },
  config = function(_, opts)
    -- Remap + and - to avoid conflict with C-a / C-x
    vim.keymap.set("n", "+", "<C-a>", { desc = "Increment number" })
    vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement number" })
    opts()
  end,
}
