-- One mini.nvim repo instead of five. Comments use Neovim's built-in `gc`.

-- Surround
-- INFO:
-- saiw surround with no whitespace
-- saw surround with whitespace
require("mini.surround").setup({
  highlight_duration = 300,
  mappings = {
    add = "sa", -- Add surrounding in Normal and Visual modes
    delete = "ds", -- Delete surrounding
    find = "sf", -- Find surrounding (to the right)
    find_left = "sF", -- Find surrounding (to the left)
    highlight = "sh", -- Highlight surrounding
    replace = "sr", -- Replace surrounding
    update_n_lines = "sn", -- Update `n_lines`

    suffix_last = "l", -- Suffix to search with "prev" method
    suffix_next = "n", -- Suffix to search with "next" method
  },
  n_lines = 20,
  respect_selection_type = false,
  search_method = "cover",
  silent = false,
})

-- File explorer
local MiniFiles = require("mini.files")
MiniFiles.setup({
  mappings = {
    go_in = "<CR>", -- Map both Enter and L to enter directories or open files
    go_in_plus = "L",
    go_out = "-",
    go_out_plus = "H",
  },
})
vim.keymap.set("n", "<leader>ee", MiniFiles.open, { desc = "Open mini file explorer" })
vim.keymap.set("n", "<leader>es", MiniFiles.synchronize, { desc = "Sync mini file explorer" })
vim.keymap.set("n", "<leader>ef", function()
  MiniFiles.open(vim.api.nvim_buf_get_name(0), false)
  MiniFiles.reveal_cwd()
end, { desc = "Toggle into currently opened file" })

-- Trailing whitespace
local miniTrailspace = require("mini.trailspace")
miniTrailspace.setup({ only_in_normal_buffers = true })
vim.keymap.set("n", "<leader>cw", function()
  miniTrailspace.trim()
end, { desc = "Erase Whitespace" })
-- Ensure highlight never reappears by removing it on CursorMoved
vim.api.nvim_create_autocmd("CursorMoved", {
  pattern = "*",
  callback = function()
    miniTrailspace.unhighlight()
  end,
})

-- Split & join arguments
local miniSplitJoin = require("mini.splitjoin")
miniSplitJoin.setup({ mappings = { toggle = "" } }) -- Disable default mapping
vim.keymap.set({ "n", "x" }, "sj", function()
  miniSplitJoin.join()
end, { desc = "Join arguments" })
vim.keymap.set({ "n", "x" }, "sk", function()
  miniSplitJoin.split()
end, { desc = "Split arguments" })

-- Better text objects: `a`/`i` + a (argument), f (call), q (quote), b (bracket), ...
-- e.g. daa deletes an argument, cif changes inside a call, vi" selects inside quotes.
require("mini.ai").setup({ n_lines = 500 })
