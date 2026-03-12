return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        -- Disable inline virtual text by default.
        -- Toggle on/off with <leader>ud (Snacks diagnostics toggle).
        virtual_text = false,
      },
    },
  },
}
