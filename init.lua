-- Neovim 0.13+ config, plugins managed by the built-in vim.pack.
if vim.fn.has("nvim-0.12") == 0 then
  vim.notify("This config needs Neovim 0.12+ (vim.pack). 0.13+ recommended.", vim.log.levels.ERROR)
  return
end

require("core") -- options + keymaps (sets <leader> before any plugin mapping)
require("pack") -- install/load plugins, then run lua/plugins/*.lua and lua/lsp/*.lua
