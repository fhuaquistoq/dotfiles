local unavailable_php_tools = { phpcs = true, ["php-cs-fixer"] = true }

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = {},
        cssls = {},
        emmet_language_server = {},
        html = {},
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Rustaceanvim owns LSP startup, so Mason only supplies the executable.
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return not unavailable_php_tools[tool]
      end, opts.ensure_installed)
      table.insert(opts.ensure_installed, "rust-analyzer")
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "css" } },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft.php = nil
    end,
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft.php = nil
    end,
  },
}
