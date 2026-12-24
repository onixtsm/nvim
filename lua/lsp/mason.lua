require("mason").setup()

require("mason-lspconfig").setup({
  automatic_enable = true, -- enables every server installed through Mason
  -- servers for mason to install
  ensure_installed = {
    "lua_ls",
    -- "ts_ls", currently using a ts plugin
    "html",
    "tailwindcss",
    "emmet_language_server", -- emmet_ls dropped: it duplicated this one
    "eslint",
    "marksman",
    "gopls",
  },
})
