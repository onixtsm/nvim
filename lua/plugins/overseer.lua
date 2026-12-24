-- Run builds/tests as background tasks. Output goes to the quickfix list, which opens
-- by itself ONLY when the compiler output contains errors (so [q / ]q jump to them).
--   <leader>bb  pick a task (Makefile targets, npm scripts, cargo, just, + the ones below)
--   <leader>br  re-run the last task
--   <leader>bt  toggle the task list (output of every task)
--   <leader>bs  run any shell command as a task
local overseer = require("overseer")

overseer.setup({
  task_list = { direction = "bottom", min_height = 10, max_height = 20 },
  component_aliases = {
    default = {
      "on_exit_set_status",
      { "on_output_quickfix", open_on_match = true },
      "on_complete_notify",
      { "on_complete_dispose", require_view = { "SUCCESS", "FAILURE" } },
    },
  },
})

-- Project tasks for the languages you actually use ------------------------------------
-- Tasks only show up in <leader>bb when their `condition` matches the current buffer.

overseer.register_template({
  name = "dafny verify",
  condition = { filetype = { "dafny" } },
  builder = function()
    return {
      cmd = { "dafny", "verify", vim.fn.expand("%:p") },
      components = {
        { "on_output_quickfix", open_on_match = true, errorformat = [[%f(%l\,%c): %trror: %m,%f(%l\,%c): %tarning: %m]] },
        "default",
      },
    }
  end,
})

overseer.register_template({
  name = "dafny run",
  condition = { filetype = { "dafny" } },
  builder = function()
    return {
      cmd = { "dafny", "run", vim.fn.expand("%:p") },
      components = {
        { "on_output_quickfix", open_on_match = true, errorformat = [[%f(%l\,%c): %trror: %m,%f(%l\,%c): %tarning: %m]] },
        "default",
      },
    }
  end,
})

local function latex_task(extra_args)
  return function()
    local cmd = { "latexmk", "-interaction=nonstopmode", "-file-line-error", "-pdf", "-auxdir=./cache" }
    vim.list_extend(cmd, extra_args)
    table.insert(cmd, vim.fn.expand("%:p"))
    return {
      cmd = cmd,
      cwd = vim.fn.expand("%:p:h"), -- so ./cache lands next to the .tex file, like your script
      components = {
        { "on_output_quickfix", open_on_match = true, errorformat = [[%f:%l: %m]] },
        "default",
      },
    }
  end
end

overseer.register_template({
  name = "latexmk watch (-pvc)",
  condition = { filetype = { "tex", "plaintex" } },
  builder = latex_task({ "-pvc" }),
})

overseer.register_template({
  name = "latexmk once",
  condition = { filetype = { "tex", "plaintex" } },
  builder = latex_task({}),
})
for _, lang in ipairs({ { "c", "cc" }, { "cpp", "c++" } }) do
  overseer.register_template({
    name = "build this file (" .. lang[2] .. ")",
    condition = { filetype = { lang[1] } },
    builder = function()
      local file = vim.fn.expand("%:p")
      return {
        cmd = { lang[2], "-Wall", "-Wextra", "-g", file, "-o", vim.fn.expand("%:p:r") },
      }
    end,
  })
end

-- Project recipes: CMake and ./*.sh scripts -------------------------------------------
-- Makefiles need nothing: overseer's built-in `make` template already lists every target.
-- These providers run on each <leader>bb and only show up when something is found.

local CMAKE_BUILD_DIR = "build"

-- Topmost CMakeLists.txt above the cwd (so add_subdirectory() projects use the real root)
local function cmake_root(dir)
  local root = vim.fs.root(dir, "CMakeLists.txt")
  while root do
    local parent = vim.fs.dirname(root)
    local up = parent ~= root and vim.fs.root(parent, "CMakeLists.txt") or nil
    if not up then
      break
    end
    root = up
  end
  return root
end

local function shell(cmd) -- list -> one shell string, so steps can be chained with &&
  return table.concat(vim.tbl_map(vim.fn.shellescape, cmd), " ")
end

overseer.register_template({
  name = "cmake",
  generator = function(search)
    local root = cmake_root(search.dir)
    if not root then
      return "No CMakeLists.txt found"
    end
    local build = root .. "/" .. CMAKE_BUILD_DIR
    local configure = {
      "cmake", "-S", root, "-B", build,
      "-DCMAKE_BUILD_TYPE=Debug",
      "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON", -- clangd picks up build/compile_commands.json
    }
    local compile = { "cmake", "--build", build, "--parallel" }

    return {
      { name = "cmake configure", builder = function() return { cmd = configure, cwd = root } end },
      { name = "cmake build", builder = function() return { cmd = compile, cwd = root } end },
      {
        name = "cmake configure + build",
        builder = function()
          return { cmd = shell(configure) .. " && " .. shell(compile), cwd = root }
        end,
      },
      {
        name = "cmake build target",
        params = { target = { type = "string", desc = "Target name" } },
        builder = function(params)
          return { cmd = { "cmake", "--build", build, "--parallel", "--target", params.target }, cwd = root }
        end,
      },
      {
        name = "ctest",
        builder = function()
          return { cmd = { "ctest", "--test-dir", build, "--output-on-failure" }, cwd = root }
        end,
      },
      {
        name = "cmake clean",
        builder = function()
          return { cmd = { "cmake", "--build", build, "--target", "clean" }, cwd = root }
        end,
      },
    }
  end,
})

-- Every *.sh in the project root becomes a task: ./build.sh, ./test.sh, ./flash.sh, ...
overseer.register_template({
  name = "shell scripts",
  generator = function(search)
    local root = vim.fs.root(search.dir, { ".git", "build.sh", "Makefile", "CMakeLists.txt" }) or search.dir
    local tasks = {}
    for _, path in ipairs(vim.fn.glob(root .. "/*.sh", false, true)) do
      local file = vim.fn.fnamemodify(path, ":t")
      local executable = vim.fn.executable(path) == 1
      tasks[#tasks + 1] = {
        name = (executable and "./" or "bash ") .. file,
        builder = function()
          return { cmd = executable and { path } or { "bash", path }, cwd = root }
        end,
      }
    end
    if #tasks == 0 then
      return "No *.sh in " .. root
    end
    return tasks
  end,
})

local map = vim.keymap.set
map("n", "<leader>bb", "<cmd>OverseerRun<CR>", { desc = "Run a task" })
map("n", "<leader>br", "<cmd>OverseerRestartLast<CR>", { desc = "Re-run last task" })
map("n", "<leader>bt", "<cmd>OverseerToggle<CR>", { desc = "Toggle task list" })
map("n", "<leader>bs", ":OverseerShell ", { desc = "Run a shell command as a task" })
