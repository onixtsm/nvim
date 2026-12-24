-- blink.cmp replaces nvim-cmp + 5 companion plugins, LuaSnip and lspkind.
-- Snippets use the built-in vim.snippet with friendly-snippets.
local function has_words_before()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  if col == 0 then
    return false
  end
  return vim.api.nvim_get_current_line():sub(col, col):match("%s") == nil
end

require("blink.cmp").setup({
  -- Same feel as your old nvim-cmp mappings
  keymap = {
    preset = "none",
    ["<CR>"] = { "accept", "fallback" },
    ["<C-y>"] = { "select_and_accept", "fallback" },
    ["<C-e>"] = { "cancel", "fallback" },
    ["<C-n>"] = { "select_next", "snippet_forward", "fallback" },
    ["<C-p>"] = { "select_prev", "snippet_backward", "fallback" },
    ["<Tab>"] = {
      "select_next",
      "snippet_forward",
      function(cmp)
        if has_words_before() then
          return cmp.show()
        end
      end,
      "fallback",
    },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-d>"] = { "hide_documentation", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    ghost_text = { enabled = true }, -- was `experimental.ghost_text`
    documentation = { auto_show = true, auto_show_delay_ms = 300 },
  },
  sources = {
    default = { "lsp", "snippets", "buffer", "path" },
  },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})
