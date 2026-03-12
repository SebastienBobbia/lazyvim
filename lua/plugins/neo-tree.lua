return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    cmd = "Neotree",
    keys = {
      {
        "<leader>fe",
        function()
          require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root() })
        end,
        desc = "Explorer NeoTree (Root Dir)",
      },
      {
        "<leader>fE",
        function()
          require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd() })
        end,
        desc = "Explorer NeoTree (cwd)",
      },
      { "<leader>e", "<leader>fe", desc = "Explorer NeoTree (Root Dir)", remap = true },
      { "<leader>E", "<leader>fE", desc = "Explorer NeoTree (cwd)", remap = true },
      {
        "<leader>ge",
        function()
          require("neo-tree.command").execute({ source = "git_status", toggle = true })
        end,
        desc = "Git Explorer",
      },
      {
        "<leader>be",
        function()
          require("neo-tree.command").execute({ source = "buffers", toggle = true })
        end,
        desc = "Buffer Explorer",
      },
    },
    deactivate = function()
      vim.cmd([[Neotree close]])
    end,
    init = function()
      vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("Neotree_start_directory", { clear = true }),
        desc = "Start Neo-tree with directory",
        once = true,
        callback = function()
          if package.loaded["neo-tree"] then
            return
          else
            local stats = vim.uv.fs_stat(vim.fn.argv(0))
            if stats and stats.type == "directory" then
              require("neo-tree")
            end
          end
        end,
      })
    end,
    opts = function(_, opts)
      opts = opts or {}

      -- Open on the right side
      opts.window = opts.window or {}
      opts.window.position = "right"

      -- Wire mini.icons directly as the icon provider.
      -- Neo-tree's default provider calls require("nvim-web-devicons") which
      -- goes through LazyVim's package.preload shim. That shim only fires when
      -- something first requires the module, which can happen after neo-tree
      -- has already rendered its first frame — leaving some files with "?".
      -- Calling MiniIcons.get() directly avoids the lazy-load race entirely.
      opts.default_component_configs = opts.default_component_configs or {}
      opts.default_component_configs.icon = opts.default_component_configs.icon or {}
      opts.default_component_configs.icon.provider = function(icon, node)
        local ok, mini_icons = pcall(require, "mini.icons")
        if not ok then return end
        if node.type == "file" or node.type == "terminal" then
          local name = node.type == "terminal" and "terminal" or node.name
          local glyph, hl, is_default = mini_icons.get("file", name)
          if not is_default then
            icon.text = glyph
            icon.highlight = hl
          end
        elseif node.type == "directory" then
          local glyph, hl, is_default = mini_icons.get("directory", node.name)
          if not is_default then
            icon.text = glyph
            icon.highlight = hl
          end
        end
      end

      -- g. mapping: set global cwd to the selected node's directory
      opts.filesystem = opts.filesystem or {}
      opts.filesystem.window = opts.filesystem.window or {}
      opts.filesystem.window.mappings = opts.filesystem.window.mappings or {}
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

          vim.cmd.cd(dir)
          vim.notify("Root (cwd) changed to: " .. dir, vim.log.levels.INFO)
        end,
        desc = "Set CWD to node (filesystem)",
      }

      return opts
    end,
  },
}
