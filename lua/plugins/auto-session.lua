require("auto-session").setup({
  auto_restore = false, -- was auto_restore_enabled
  suppressed_dirs = { "~/", "~/Downloads", "~/Documents" }, -- was auto_session_suppress_dirs
})

vim.keymap.set("n", "<leader>wr", "<cmd>SessionRestore<CR>", { desc = "Restore session for cwd" })
vim.keymap.set("n", "<leader>ws", "<cmd>SessionSave<CR>", { desc = "Save session for auto session root dir" })
