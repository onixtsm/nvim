-- Plugin list. vim.pack clones missing plugins on first start, records exact commits in
-- nvim-pack-lock.json (commit it) and loads each plugin as soon as vim.pack.add() returns.
--
--   update all:   :lua vim.pack.update()
--   update one:   :lua vim.pack.update({ "gitsigns.nvim" })
--   remove:       delete it below, then :lua vim.pack.del({ "name" })
--   list:         :lua vim.print(vim.pack.get())
--
-- Per-plugin setup lives in lua/plugins/*.lua and lua/lsp/*.lua. Rename a file to
-- *.disable (as before) to skip it.

local function gh(repo)
  return "https://github.com/" .. repo
end

-- Build hooks: must be defined BEFORE the vim.pack.add() that installs the plugin.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user-pack-hooks", { clear = true }),
  callback = function(ev)
    local name, kind, path = ev.data.spec.name, ev.data.kind, ev.data.path
    if kind ~= "install" and kind ~= "update" then
      return
    end
    if name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = path }):wait()
    elseif name == "nvim-treesitter" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  -- UI
  gh("ellisonleao/gruvbox.nvim"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-lualine/lualine.nvim"),
  gh("lukas-reineke/indent-blankline.nvim"),
  gh("catgoose/nvim-colorizer.lua"),
  gh("OXY2DEV/markview.nvim"),

  -- Treesitter (main branch rewrite; needs a C compiler and the tree-sitter CLI)
  gh("nvim-treesitter/nvim-treesitter"),
  gh("windwp/nvim-ts-autotag"),

  -- Editing and workflow
  gh("nvim-mini/mini.nvim"),
  gh("windwp/nvim-autopairs"),
  gh("folke/todo-comments.nvim"),
  gh("folke/trouble.nvim"),
  gh("rmagatti/auto-session"),
  gh("motosir/skel-nvim"),
  gh("3rd/sqlite.nvim"),
  gh("Darkskittlz/time-tracker-fork.nvim"),

  -- Terminal and builds
  { src = gh("akinsho/toggleterm.nvim"), version = vim.version.range("2.*") },
  { src = gh("stevearc/overseer.nvim"), version = vim.version.range("2.*") },

  -- Finding things
  gh("nvim-lua/plenary.nvim"),
  gh("nvim-telescope/telescope.nvim"),
  gh("nvim-telescope/telescope-fzf-native.nvim"),
  gh("nvim-telescope/telescope-ui-select.nvim"),
  gh("cagve/telescope-texsuite"),

  -- Git
  gh("lewis6991/gitsigns.nvim"),
  gh("tpope/vim-fugitive"),
  gh("ThePrimeagen/git-worktree.nvim"),

  -- LSP
  gh("mason-org/mason.nvim"),
  gh("mason-org/mason-lspconfig.nvim"),
  gh("neovim/nvim-lspconfig"), -- ships the default server configs (lsp/*.lua)

  -- Completion (stay on v1.x; v2 is still in flux and needs blink.lib)
  gh("rafamadriz/friendly-snippets"),
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
})

-- Run every lua/<dir>/*.lua (alphabetical). One broken file reports an error
-- instead of aborting the rest of startup.
local function load_dir(dir)
  local mods = {}
  for name, kind in vim.fs.dir(vim.fn.stdpath("config") .. "/lua/" .. dir) do
    if kind == "file" and name:match("%.lua$") then
      mods[#mods + 1] = (name:gsub("%.lua$", ""))
    end
  end
  table.sort(mods)
  for _, mod in ipairs(mods) do
    local ok, err = pcall(require, dir .. "." .. mod)
    if not ok then
      vim.notify(("Error in %s.%s:\n%s"):format(dir, mod, err), vim.log.levels.ERROR)
    end
  end
end

load_dir("plugins")
load_dir("lsp")
