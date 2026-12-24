-- Numbers
vim.opt.nu = true
vim.opt.relativenumber = true

-- Tabs
local tabsize = 2
vim.opt.tabstop = tabsize
vim.opt.softtabstop = tabsize
vim.opt.shiftwidth = tabsize
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false

-- Saves
vim.opt.swapfile = false
vim.opt.backup = false
local undodir = os.getenv("HOME") .. "/.cache/nvim/undodir"
vim.fn.mkdir(undodir, "p") -- undofile silently does nothing if this is missing
vim.opt.undodir = undodir
vim.opt.undofile = true

-- Search
vim.opt.incsearch = true
vim.opt.inccommand = "split"
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- 2025 defaults
vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "auto"

vim.opt.foldenable = true
vim.opt.foldmethod = "manual"
vim.opt.foldlevel = 99
vim.opt.foldcolumn = "0"

vim.opt.backspace = { "start", "eol", "indent" }

vim.opt.splitright = true
vim.opt.splitbelow = false -- Split on top always

vim.opt.isfname:append("@-@")
vim.opt.updatetime = 50
vim.opt.colorcolumn = "0" -- do not need to show where is 80th column

vim.opt.hlsearch = true

vim.opt.mouse = "a"

vim.g.editorconfig = true

-- Per-project config: put a .nvim.lua (or .nvim/init.lua) in a project root to set
-- makeprg, overseer tasks, etc. Neovim asks once per file/change (:trust) before running it.
vim.opt.exrc = true

-- Sessions (used by auto-session)
vim.opt.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"

-- Setting the clipboard at startup can be slow, so defer it.
vim.schedule(function()
  vim.opt.clipboard:append("unnamedplus")
end)

-- Autosave on FocusLost (normal, named, writable buffers only)
vim.api.nvim_create_autocmd("FocusLost", {
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_get_name(buf) ~= "" and vim.bo[buf].buftype == "" and vim.bo[buf].modifiable then
      vim.api.nvim_command("silent! write")
    end
  end,
})
