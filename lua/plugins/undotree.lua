-- Built-in undo tree (0.12+) replaces mbbill/undotree; loaded on first use.
vim.keymap.set("n", "<leader>u", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, { desc = "Toggle undo tree" })
