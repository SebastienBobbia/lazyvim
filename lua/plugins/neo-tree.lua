return {
  "nvim-neo-tree/neo-tree.nvim",
  keys = {
    {
      "<leader>fe",
      function()
        require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root(), position = "right" })
      end,
      desc = "Explorer NeoTree (Root Dir)",
    },
    {
      "<leader>fE",
      function()
        require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd(), position = "right" })
      end,
      desc = "Explorer NeoTree (cwd)",
    },
    { "<leader>e", "<leader>fe", desc = "Explorer NeoTree (Root Dir)", remap = true },
    { "<leader>E", "<leader>fE", desc = "Explorer NeoTree (cwd)", remap = true },
    {
      "<leader>ge",
      function()
        require("neo-tree.command").execute({ source = "git_status", toggle = true, position = "right" })
      end,
      desc = "Git Explorer",
    },
    {
      "<leader>be",
      function()
        require("neo-tree.command").execute({ source = "buffers", toggle = true, position = "right" })
      end,
      desc = "Buffer Explorer",
    },
  },
  opts = {
    window = {
      position = "right",
      mappings = {},
    },
    filesystem = {
      window = {
        mappings = {
          ["g."] = function(state)
            local node = state.tree:get_node()
            local path = node.type == "directory" and node:get_id() or node:get_parent_id()
            vim.fn.chdir(path)
            vim.cmd("lcd " .. path)
          end,
        },
      },
    },
  },
}
