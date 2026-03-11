return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    window = {
      position = "right",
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
