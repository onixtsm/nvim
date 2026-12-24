-- nvim-treesitter `main` is a rewrite: it only installs parsers. Highlighting is
-- started per buffer below (this replaces the FileType autocmd that was in options.lua).
require("nvim-treesitter").setup({})

-- Installed asynchronously; parsers that are already present are skipped.
require("nvim-treesitter").install({
  "json", "javascript", "typescript", "tsx",
  "go", "yaml", "html", "css", "python",
  "http", "markdown", "markdown_inline", "bash",
  "lua", "vim", "gitignore", "query", "vimdoc",
  "c", "java", "make", "disassembly", "matlab",
  "nasm", "tcl", "vhdl",
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user-treesitter-start", { clear = true }),
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf) -- quietly skips filetypes without a parser
  end,
})

-- Auto close/rename html-ish tags
require("nvim-ts-autotag").setup({
  opts = {
    enable_close = true,
    enable_rename = true,
    enable_close_on_slash = false,
  },
})
