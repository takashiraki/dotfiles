return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        php_cs_fixer = {
          command = "docker",
          args = { "compose", "exec", "-T", "php", "php-cs-fixer", "fix", "$FILENAME" },
        },
      },
      formatters_by_ft = {
        php = { "php_cs_fixer" },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        phpactor = {
          cmd = { "docker", "compose", "exec", "-T", "php", "phpactor", "language-server" },
        },
      },
    },
  },
}
