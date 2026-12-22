# AGENTS.md

- Check a change with `nvim --headless +qa`. It exits 0 even on Lua errors, so treat any output as a failure.
- Run `stylua .` after editing Lua. Formatting normally happens on save inside nvim (conform), and your edits skip that step.
- A new plugin spec installs itself the next time nvim starts. Don't run `:Lazy sync`/`update` unless asked, because they move every pin in `lazy-lock.json`.
- nvim-treesitter tracks its `main` rewrite, which has no `nvim-treesitter.configs` or `ensure_installed`. Highlighting comes from the `vim.treesitter.start` autocmd, and parsers from `:TSInstall <lang>`.
- `colors/one-light-dz.lua` is hand-rolled and starts with `highlight clear`. Add each new plugin's highlight groups there, using the palette locals.
- `<C-j>`/`<C-k>` cycle windows globally. If a plugin maps them buffer-locally, delete those maps in its `on_attach`, as `lua/plugins/nvim-tree.lua` does.
