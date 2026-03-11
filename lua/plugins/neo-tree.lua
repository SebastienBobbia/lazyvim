return {
  {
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
    opts = function(_, opts)
      opts = opts or {}
      opts.filesystem = opts.filesystem or {}
      opts.filesystem.window = opts.filesystem.window or {}
      opts.filesystem.window.mappings = opts.filesystem.window.mappings or {}

      -- In neo-tree filesystem view: "g." = set cwd to selected node
      opts.filesystem.window.mappings["g."] = {
        function(state)
          local node = state.tree and state.tree:get_node()
          if not node then
            vim.notify("Neo-tree: no node under cursor", vim.log.levels.WARN)
            return
          end

          local path = node.path or node:get_id()
          if not path or path == "" then
            vim.notify("Neo-tree: cannot determine node path", vim.log.levels.WARN)
            return
          end

          local dir
          if vim.fn.isdirectory(path) == 1 then
            dir = path
          else
            dir = vim.fn.fnamemodify(path, ":h")
          end

          if not dir or dir == "" then
            vim.notify("Neo-tree: empty directory path", vim.log.levels.WARN)
            return
          end

          vim.fn.chdir(dir)
          vim.cmd("lcd " .. vim.fn.fnameescape(dir))
          vim.notify("Root (cwd) changed to: " .. dir, vim.log.levels.INFO)
        end,
        desc = "Set CWD to node (filesystem)",
      }

      return opts
    end,
  },
}
