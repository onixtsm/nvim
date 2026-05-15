return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")

      local parsers = {
        "json", "javascript", "typescript", "tsx",
        "go", "yaml", "html", "css", "python",
        "http", "markdown", "markdown_inline", "bash",
        "lua", "vim", "gitignore", "query", "vimdoc",
        "c", "java", "make", "disassembly", "matlab",
        "nasm", "tcl", "vhdl",
      }

      for _, parser in ipairs(parsers) do
        ts.install(parser)
      end
    end,
  },
-- NOTE: js,ts,jsx,tsx Auto Close Tags
  {
    "windwp/nvim-ts-autotag",
    enabled = true,
    ft = { "html", "xml", "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte" },
    config = function()
      -- Independent nvim-ts-autotag setup
      require("nvim-ts-autotag").setup({
        opts = {
          enable_close = true,             -- Auto-close tags
          enable_rename = true,            -- Auto-rename pairs
          enable_close_on_slash = false,   -- Disable auto-close on trailing `</`
        },
        per_filetype = {
          ["html"] = {
            enable_close = true,   -- Disable auto-closing for HTML
          },
          ["typescriptreact"] = {
            enable_close = true,   -- Explicitly enable auto-closing (optional, defaults to `true`)
          },
        },
      })
    end,
  },
}
