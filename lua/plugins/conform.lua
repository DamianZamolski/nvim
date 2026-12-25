return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      rust = { "rustfmt" },
      javascript = { "oxfmt" },
      javascriptreact = { "oxfmt" },
      json = { "oxfmt" },
      jsonc = { "oxfmt" },
      typescript = { "oxfmt" },
      typescriptreact = { "oxfmt" },
    },
    formatters = {
      -- oxfmt-bin (AUR) has no --stdin-filepath, so format a temp file in place
      oxfmt = { args = { "$FILENAME" }, stdin = false },
    },
    format_on_save = {
      timeout_ms = 500,
    },
  },
}
