-- lua/plugins/telescope.lua
return {
  {
    "nvim-telescope/telescope.nvim",
    version = false, -- use HEAD; LazyVim telescope extra recommends this
    dependencies = { "nvim-lua/plenary.nvim" },

    -- 🔥 Override LazyVim defaults for <leader>/ and <leader>ff
    keys = {
      {
        "<leader>/",
        function()
          require("telescope.builtin").live_grep()
        end,
        desc = "Grep (custom)",
      },
      {
        "<leader>ff",
        function()
          require("telescope.builtin").find_files()
        end,
        desc = "Find Files (custom)",
      },
    },

    opts = function(_, opts)
      opts = opts or {}
      opts.defaults = opts.defaults or {}
      opts.pickers = opts.pickers or {}
      opts.defaults.layout_config = opts.defaults.layout_config or {}

      -------------------------------------------------------------
      -- CUSTOM vimgrep_arguments (your config)
      -------------------------------------------------------------
      opts.defaults.vimgrep_arguments = {
        "rg",
        "--follow",
        "--hidden",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--trim",
        "--encoding",
        "windows-1252",
        "--text",

        -- hard exclude .svn
        "-g",
        "!**/.svn/**",

        -- Visual FoxPro containers/classes
        "-g",
        "!**/*.vct",
        "-g",
        "!**/*.vcx",
        "--iglob",
        "!*.vct",
        "--iglob",
        "!*.vcx",

        -- other binary junk
        "-g",
        "!**/*.exe",
        "-g",
        "!**/*.sct",
        "-g",
        "!**/*.scx",
        "-g",
        "!**/*.SCT",
        "-g",
        "!**/*.SCX",
        "-g",
        "!**/*.bak",
        "-g",
        "!**/*.app",
        "-g",
        "!**/*.dll",
      }

      -------------------------------------------------------------
      -- CUSTOM file ignore patterns
      -------------------------------------------------------------
      opts.defaults.file_ignore_patterns = {
        "%.svn[\\/]",
        "%.vct$",
        "%.vcx$",
        "%.VCT$",
        "%.VCX$",
      }

      -------------------------------------------------------------
      -- CUSTOM layout
      -------------------------------------------------------------
      opts.defaults.layout_strategy = "flex"
      opts.defaults.layout_config.width = 0.98
      opts.defaults.layout_config.height = 0.98
      opts.defaults.layout_config.horizontal = {
        preview_width = 0.6,
        prompt_position = "bottom",
      }

      -------------------------------------------------------------
      -- CUSTOM find_files backend
      -------------------------------------------------------------
      opts.pickers.find_files = {
        find_command = {
          "rg",
          "--files",
          "--hidden",
          "-g",
          "!**/.svn/**",
          "-g",
          "!**/*.vct",
          "-g",
          "!**/*.vcx",
          "--iglob",
          "!*.vct",
          "--iglob",
          "!*.vcx",
        },
      }

      return opts
    end,
  },
}
