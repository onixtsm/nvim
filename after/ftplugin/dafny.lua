vim.keymap.set("n", "<F2>", ":w<CR> :!dafny verify %<CR>")
vim.keymap.set("n", "<F5>", ":w<CR> :!dafny run %<CR>")
vim.bo.commentstring = "// %s"
