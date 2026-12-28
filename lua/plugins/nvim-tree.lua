return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  lazy = false,
  init = function()
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
  end,
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<cr>" },
  },
  opts = {
    on_attach = function(bufnr)
      require("nvim-tree.api").map.on_attach.default(bufnr)
      vim.keymap.del("n", "<C-k>", { buffer = bufnr })
    end,
  },
  config = function(_, opts)
    require("nvim-tree").setup(opts)
    local api = require("nvim-tree.api")
    api.events.subscribe(api.events.Event.TreeOpen, function()
      -- an empty local winbar falls back to the global one
      vim.wo[api.tree.winid()].winbar = " "
    end)
  end,
}
