vim.cmd.colorscheme("one-light-dz")
require("config.lazy")

vim.opt.completeopt = { "menuone", "noselect", "popup" }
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

vim.lsp.config("tsc", {
  cmd = { "tsc", "--lsp", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tsconfig.json", "package.json", ".git" },
})
vim.lsp.enable("tsc")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})

local telescope = require("telescope.builtin")
vim.keymap.set("n", "gf", telescope.find_files)
vim.keymap.set("n", "g/", telescope.live_grep)
vim.keymap.set("n", "gi", vim.lsp.buf.implementation)
vim.keymap.set("n", "gs", function()
  local client = vim.lsp.get_clients({ bufnr = 0, name = "tsc" })[1]
  if not client then
    return
  end
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("custom/textDocument/sourceDefinition", params, function(_, result)
    local location = vim.islist(result) and result[1] or result
    if location then
      vim.lsp.util.show_document(location, client.offset_encoding, { focus = true })
    end
  end)
end)
vim.keymap.set("n", "<leader>w", vim.cmd.write)
vim.keymap.set("n", "<leader>q", vim.cmd.quit)
vim.keymap.set({ "n", "x" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "x" }, "<leader>Y", '"+Y')
vim.keymap.set({ "n", "x" }, "<leader>1", ":sort<CR>")
vim.keymap.set({ "n", "x" }, "<leader>2", ":sort!<CR>")
vim.keymap.set("n", "<C-j>", "<C-w>w")
vim.keymap.set("n", "<C-k>", "<C-w>W")
