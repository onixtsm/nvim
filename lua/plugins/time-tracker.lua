-- Needs `sqlite3` on your PATH (used by sqlite.nvim). Deferred so it never slows startup,
-- and guarded so a missing sqlite3 gives one warning instead of a stack trace.
vim.schedule(function()
  local ok, err = pcall(function()
    require("time-tracker").setup({
      data_file = vim.fn.stdpath("data") .. "/time-tracker.db",
    })
  end)
  if not ok then
    vim.notify("time-tracker disabled: " .. tostring(err):match("[^\n]+"), vim.log.levels.WARN)
  end
end)
