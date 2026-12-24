-- LSP keybinds
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    -- Check `:help vim.lsp.*` for documentation on any of the below functions
    local opts = { buffer = ev.buf, silent = true }

    opts.desc = "Show LSP references"
    vim.keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)

    opts.desc = "Go to declaration"
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)

    opts.desc = "Show LSP definitions"
    vim.keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts)

    opts.desc = "Show LSP implementations"
    vim.keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)

    opts.desc = "Show LSP type definitions"
    vim.keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)

    opts.desc = "See available code actions"
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

    opts.desc = "Smart rename"
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)

    opts.desc = "Show buffer diagnostics"
    vim.keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)

    opts.desc = "Show line diagnostics"
    vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)

    opts.desc = "Show documentation for what is under cursor"
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)

    vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
  end,
})

-- Diagnostic signs, one icon per severity
local signs = {
  [vim.diagnostic.severity.ERROR] = " ",
  [vim.diagnostic.severity.WARN] = " ",
  [vim.diagnostic.severity.HINT] = "󰠠 ",
  [vim.diagnostic.severity.INFO] = " ",
}

vim.diagnostic.config({
  signs = { text = signs },
  virtual_lines = { current_line = true },
  underline = true,
  update_in_insert = false,
})

-- Every server gets blink.cmp's completion capabilities
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      completion = { callSnippet = "Replace" },
      workspace = {
        library = {
          [vim.fn.expand("$VIMRUNTIME/lua")] = true,
          [vim.fn.stdpath("config") .. "/lua"] = true,
        },
      },
    },
  },
})

vim.lsp.config("emmet_language_server", {
  filetypes = {
    "css", "eruby", "html", "javascript", "javascriptreact",
    "less", "sass", "scss", "pug", "typescriptreact",
  },
  init_options = {
    includeLanguages = {},
    excludeLanguages = {},
    extensionsPath = {},
    preferences = {},
    showAbbreviationSuggestions = true,
    showExpandedAbbreviation = "always",
    showSuggestionsAsSnippets = false,
    syntaxProfiles = {},
    variables = {},
  },
})

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=never",
    "--completion-style=detailed",
    "--function-arg-placeholders=1",
    "--fallback-style=llvm",
  },
  init_options = {
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
})

-- nvim-lspconfig's clangd also lists the compound filetypes "c.doxygen" / "cpp.doxygen", which
-- checkhealth reports as unknown. They only exist if you set g:load_doxygen_syntax, so drop them.
vim.lsp.config("clangd", {
  filetypes = vim.tbl_filter(function(ft)
    return not ft:find("%.doxygen$")
  end, vim.lsp.config.clangd.filetypes or {}),
})

-- NOTE: kept as you had it. nvim-lspconfig's default is { "dafny", "server" } and
-- "--error-limit 0" is passed as ONE argument here; if Dafny rejects it, split it
-- into "--error-limit", "0" or delete this block.
vim.lsp.config("dafny", {
  -- "dfy" in the default list is a file extension, not a filetype (checkhealth warns about it)
  filetypes = { "dafny" },
  cmd = { "dafny", "server", "--error-limit 0" },
})

-- gopls and ts_ls overrides were dropped: the default configs from nvim-lspconfig
-- already find the right roots (your root_dir code ran once at startup for buffer 0,
-- and ts_ls is not installed since you use a ts plugin).

-- Mason's automatic_enable only covers servers installed through Mason, so these are explicit.
vim.lsp.enable({ "clangd", "texlab", "dafny" })
