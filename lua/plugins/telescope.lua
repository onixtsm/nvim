local telescope = require("telescope")
local actions = require("telescope.actions")
local builtin = require("telescope.builtin")

telescope.setup({
  defaults = {
    path_display = { "smart" },
    mappings = {
      i = {
        ["<C-k>"] = actions.move_selection_previous,
        ["<C-j>"] = actions.move_selection_next,
      },
    },
    -- was outside `defaults` before, where telescope ignores it
    file_ignore_patterns = { "%.a$", "%.o$", "%.obj$", "%.so$", "%.bin$", "^build/", "%.elf$" },
  },
  extensions = {
    ["ui-select"] = { require("telescope.themes").get_dropdown() },
  },
})

-- Missing extensions (e.g. fzf not built yet) must not break startup.
pcall(telescope.load_extension, "fzf")
pcall(telescope.load_extension, "texsuite")
pcall(telescope.load_extension, "ui-select") -- routes vim.ui.select (code actions, z=) through telescope
pcall(telescope.load_extension, "git_worktree")

-- Keymaps
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fG", builtin.git_files, { desc = "Telescope find git files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
vim.keymap.set("n", "<leader>fm", builtin.man_pages, { desc = "Telescope man pages" })
vim.keymap.set("n", "<leader>fq", builtin.quickfix, { desc = "Telescope quickfix list" })
vim.keymap.set("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "Fuzzy find recent files" })
vim.keymap.set("n", "<leader>fW", function()
  builtin.grep_string({ search = vim.fn.expand("<cWORD>") })
end, { desc = "Find Connected Words under cursor" })



local map = vim.keymap.set
-- Fun ones
map("n", "<leader>fc", builtin.colorscheme, { desc = "Colorschemes (live preview)" })
map("n", "<leader>fH", builtin.highlights, { desc = "Highlight groups" })
map("n", "<leader>fk", builtin.keymaps, { desc = "Search your keymaps" })
map("n", "<leader>fR", builtin.resume, { desc = "Resume last picker" })
map("n", "<leader>fz", builtin.spell_suggest, { desc = "Spelling suggestions" })

-- Navigating the buffer
map("n", "<leader>f/", builtin.current_buffer_fuzzy_find, { desc = "Fuzzy find in buffer" })
map("n", "<leader>f?", function()
  builtin.live_grep({ grep_open_files = true })
end, { desc = "Grep in open buffers" })
map("n", "<leader>fj", builtin.jumplist, { desc = "Jumplist" })
map("n", "<leader>f'", builtin.marks, { desc = "Marks" })
map("n", '<leader>f"', builtin.registers, { desc = "Registers" })
map("n", "<leader>f:", builtin.command_history, { desc = "Command history" })

-- Code
map("n", "<leader>fs", builtin.lsp_document_symbols, { desc = "Document symbols" })
map("n", "<leader>fS", builtin.lsp_dynamic_workspace_symbols, { desc = "Workspace symbols" })

-- Git
map("n", "<leader>go", builtin.git_branches, { desc = "Git branches (checkout)" })
map("n", "<leader>gc", builtin.git_commits, { desc = "Git commits" })
map("n", "<leader>gC", builtin.git_bcommits, { desc = "Git commits for this file" })

-- Config and plugin source, handy with vim.pack
map("n", "<leader>fn", function()
  builtin.find_files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Neovim config files" })
map("n", "<leader>fP", function()
  builtin.find_files({ cwd = vim.fn.stdpath("data") .. "/site/pack/core/opt" })
end, { desc = "Installed plugin source" })
