-- A persistent terminal you can pop open and away, instead of fighting :terminal.
--   <C-\>        toggle the terminal (works from normal AND terminal mode)
--   <C-\> twice  never needed: the shell keeps running while hidden
--   <Esc><Esc>   leave terminal mode (a single <Esc> still goes to the program)
--   <A-h/j/k/l>  move between windows from inside a terminal
--   3<C-\>       a second/third independent terminal (count = terminal id)
require("toggleterm").setup({
  open_mapping = [[<C-\>]],
  insert_mappings = false, -- keep <C-\><C-o> / <C-\><C-n> working in insert mode
  direction = "float",
  float_opts = { border = "rounded" },
  shade_terminals = false,
  start_in_insert = true,
  persist_mode = false, -- always come back in insert mode
  close_on_exit = true,
  size = function(term)
    if term.direction == "horizontal" then
      return 15
    elseif term.direction == "vertical" then
      return math.floor(vim.o.columns * 0.4)
    end
  end,
  on_open = function(term)
    local opts = { buffer = term.bufnr }
    vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], opts)
    vim.keymap.set("t", "<A-h>", [[<C-\><C-n><C-w>h]], opts)
    vim.keymap.set("t", "<A-j>", [[<C-\><C-n><C-w>j]], opts)
    vim.keymap.set("t", "<A-k>", [[<C-\><C-n><C-w>k]], opts)
    vim.keymap.set("t", "<A-l>", [[<C-\><C-n><C-w>l]], opts)
  end,
})

-- Plain :terminal buffers: no line numbers, start typing right away
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("user-term-open", { clear = true }),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.cmd.startinsert()
  end,
})

local map = vim.keymap.set
map("n", "<leader>tt", "<cmd>ToggleTerm<CR>", { desc = "Toggle terminal" })
map("n", "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", { desc = "Floating terminal" })
map("n", "<leader>th", "<cmd>ToggleTerm direction=horizontal<CR>", { desc = "Terminal below" })
map("n", "<leader>tv", "<cmd>ToggleTerm direction=vertical<CR>", { desc = "Terminal on the side" })
-- REPL style: run what you are looking at in the terminal
map("n", "<leader>tl", "<cmd>ToggleTermSendCurrentLine<CR>", { desc = "Send line to terminal" })
map("x", "<leader>tl", "<cmd>ToggleTermSendVisualLines<CR>", { desc = "Send selection to terminal" })
