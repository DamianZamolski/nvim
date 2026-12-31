return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      openscad = { lsp_format = "prefer" },
      rust = { "rustfmt" },
      css = { "oxfmt" },
      javascript = { "oxfmt" },
      javascriptreact = { "oxfmt" },
      json = { "oxfmt" },
      jsonc = { "oxfmt" },
      typescript = { "oxfmt" },
      typescriptreact = { "oxfmt" },
      zsh = { "shfmt" },
    },
    formatters = {
      oxfmt = { args = { "$FILENAME" }, stdin = false },
    },
    format_on_save = {
      timeout_ms = 500,
    },
  },
}
