return {
  "neovim/nvim-lspconfig",
  config = function()
    vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
    vim.opt.autocomplete = true
    vim.opt.complete = { "o", ".^5", "w^5", "b^5" }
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
    vim.lsp.enable("tsc")
  end,
}
