-- fugitive
vim.keymap.set("n", "<leader>gg", vim.cmd.Git)

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = vim.api.nvim_create_augroup("myFugitive", {}),
  pattern = "*",
  callback = function()
    if vim.bo.ft ~= "fugitive" then
      return
    end

    local opts = { buffer = vim.api.nvim_get_current_buf(), remap = false }

    vim.keymap.set("n", "<leader>P", function()
      vim.cmd.Git("push")
    end, opts)

    -- NOTE: rebase always
    vim.keymap.set("n", "<leader>p", function()
      vim.cmd.Git({ "pull", "--rebase" })
    end, opts)

    -- NOTE: easy set up branch that wasn't setup properly
    vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts)
  end,
})

-- gitsigns
require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")

    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    -- Navigation (next_hunk/prev_hunk are deprecated in favour of nav_hunk)
    map("n", "]h", function()
      gs.nav_hunk("next")
    end, "Next Hunk")
    map("n", "[h", function()
      gs.nav_hunk("prev")
    end, "Prev Hunk")

    -- Actions
    map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
    map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")

    map("v", "<leader>gs", function() -- stage selected hunk
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage hunk")
    map("v", "<leader>gr", function() -- reset selected hunk
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset hunk")

    map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
    map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
    map("n", "<leader>gu", gs.undo_stage_hunk, "Undo stage hunk")
    map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
    map("n", "<leader>gbl", function()
      gs.blame_line({ full = true })
    end, "Blame line")
    map("n", "<leader>gB", gs.toggle_current_line_blame, "Toggle line blame")
    map("n", "<leader>gd", gs.diffthis, "Diff this")
    map("n", "<leader>gD", function()
      gs.diffthis("~")
    end, "Diff this ~")

    -- Text object
    map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Gitsigns select hunk")
  end,
})

-- git-worktree (telescope extension is loaded in telescope.lua)
-- HACK: by default in the picker
-- <Enter> - switches to that worktree
-- <c-d> - deletes that worktree
-- <c-f> - toggles forcing of the next deletion
require("git-worktree").setup()

vim.keymap.set("n", "<leader>wl", function()
  require("telescope").extensions.git_worktree.git_worktrees()
end, { desc = "list Git Worktree" })

vim.keymap.set("n", "<leader>wc", function()
  require("telescope").extensions.git_worktree.create_git_worktree()
end, { desc = "Create Git Worktree Branches" })
