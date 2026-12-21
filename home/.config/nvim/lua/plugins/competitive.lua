local naming = require("competitive.naming")

local function problem_file(task, extension)
  return naming.problem(task) .. "." .. extension
end

return {
  {
    "xeluxee/competitest.nvim",
    main = "competitest",
    dependencies = { "MunifTanjim/nui.nvim" },
    cmd = "CompetiTest",
    keys = {
      { "<leader>jc", "<cmd>CompetiTest receive contest<cr>", desc = "Receive contest" },
      { "<leader>jp", "<cmd>CompetiTest receive problem<cr>", desc = "Receive problem" },
      { "<leader>jt", "<cmd>CompetiTest receive testcases<cr>", desc = "Receive testcases" },
      { "<leader>jP", "<cmd>CompetiTest receive persistently<cr>", desc = "Receive persistently" },
      { "<leader>jx", "<cmd>CompetiTest receive stop<cr>", desc = "Stop receiving" },
      { "<leader>jr", "<cmd>CompetiTest run<cr>", desc = "Run testcases" },
      { "<leader>jR", "<cmd>CompetiTest run_no_compile<cr>", desc = "Run without compiling" },
      { "<leader>ju", "<cmd>CompetiTest show_ui<cr>", desc = "Show testcase results" },
      { "<leader>ja", "<cmd>CompetiTest add_testcase<cr>", desc = "Add testcase" },
      { "<leader>je", "<cmd>CompetiTest edit_testcase<cr>", desc = "Edit testcase" },
      { "<leader>jd", "<cmd>CompetiTest delete_testcase<cr>", desc = "Delete testcase" },
      { "<leader>jf", "<cmd>CompetiTest convert auto<cr>", desc = "Convert testcase storage" },
    },
    opts = {
      companion_port = 27121,
      receive_print_message = true,
      received_files_extension = "cpp",
      received_problems_prompt_path = false,
      received_contests_prompt_directory = false,
      received_contests_prompt_extension = false,
      received_problems_path = function(task, extension)
        return vim.fs.joinpath(vim.fn.getcwd(), problem_file(task, extension))
      end,
      received_contests_directory = function(task)
        return vim.fs.joinpath(vim.fn.getcwd(), naming.contest(task))
      end,
      received_contests_problems_path = problem_file,
      template_file = vim.fs.joinpath(vim.fn.stdpath("config"), "templates", "base.$(FEXT)"),
      evaluate_template_modifiers = true,
      date_format = "%Y-%m-%d",
      compile_command = {
        cpp = { exec = "g++", args = { "-std=c++20", "-O2", "-Wall", "-Wextra", "-DLOCAL", "$(FNAME)", "-o", "$(FNOEXT)" } },
        c = { exec = "gcc", args = { "-std=c17", "-O2", "-Wall", "-Wextra", "$(FNAME)", "-o", "$(FNOEXT)" } },
        rust = { exec = "rustc", args = { "--crate-name", "solution", "$(FNAME)", "-o", "$(FNOEXT)" } },
        go = { exec = "go", args = { "build", "-o", "$(FNOEXT)", "$(FNAME)" } },
      },
      run_command = {
        go = { exec = "./$(FNOEXT)" },
        python = { exec = "python3", args = { "$(FNAME)" } },
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = { { "<leader>j", group = "Competitive" } },
    },
  },
}
