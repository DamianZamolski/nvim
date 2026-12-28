vim.cmd.colorscheme("one-light-dz")
require("config.lazy")

vim.opt.autocomplete = true
vim.opt.complete = { "o", ".^5", "w^5", "b^5" }
vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
vim.opt.expandtab = true
vim.opt.laststatus = 0
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.ruler = false
vim.opt.shiftwidth = 2
vim.opt.swapfile = false
vim.opt.tabstop = 2
vim.opt.winbar = "%f%( %m%)"
vim.opt.wrap = false

vim.api.nvim_create_autocmd("FileType", {
  pattern = "TelescopePrompt",
  callback = function()
    vim.opt_local.autocomplete = false
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})

vim.lsp.config("tsc", {
  cmd = { "tsc", "--lsp", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tsconfig.json", "package.json", ".git" },
})
vim.lsp.enable("tsc")

vim.diagnostic.config({
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end
    end,
  },
})

local telescope = require("telescope.builtin")
vim.keymap.set("n", "gf", telescope.find_files)
vim.keymap.set("n", "g/", telescope.live_grep)
vim.keymap.set("n", "gb", telescope.buffers)
vim.keymap.set("n", "gh", telescope.help_tags)
vim.keymap.set("n", "gc", telescope.commands)
vim.keymap.set("n", "<leader>w", vim.cmd.write)
vim.keymap.set("n", "<leader>q", vim.cmd.quit)
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "x" }, "<leader>Y", '"+Y')
vim.keymap.set({ "n", "x" }, "<leader>1", ":sort<CR>")
vim.keymap.set({ "n", "x" }, "<leader>2", ":sort!<CR>")
vim.keymap.set("n", "<C-j>", "<C-w>w")
vim.keymap.set("n", "<C-k>", "<C-w>W")
