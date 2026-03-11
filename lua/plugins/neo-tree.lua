return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.filesystem = opts.filesystem or {}
      opts.filesystem.window = opts.filesystem.window or {}
      opts.filesystem.window.mappings = opts.filesystem.window.mappings or {}
      
      -- Configure window to respect existing splits (don't resize other windows)
      opts.window = opts.window or {}
      opts.window.position = "right"
      opts.window.width = 40
      opts.window.auto_expand_width = false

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

          -- change global + local cwd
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
