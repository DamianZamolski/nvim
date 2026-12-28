As of 2026-12-28

# Is nvim-lspconfig still needed?

Context: Neovim `NVIM v0.13.0` (`nvim --version`), runtime at `/usr/share/nvim/runtime` (`$VIMRUNTIME`).
nvim-lspconfig pinned at `7a253809d86cb404ca0d9047882fef8f5254350e` (`lazy-lock.json:4`), checked out at `~/.local/share/nvim/lazy/nvim-lspconfig`.
User spec: `lua/plugins/nvim-lspconfig.lua` sets completion options, the `TelescopePrompt` and `LspAttach` autocmds, and calls `vim.lsp.enable("tsc")`. The config has no `lsp/` dir.

Paths below are relative to `$VIMRUNTIME` (`/usr/share/nvim/runtime/`) or to the plugin checkout (`nvim-lspconfig/`).

## 1. What core Neovim provides

- **`vim.lsp.config(name, cfg)`** defines or extends a config. `'*'` applies to all clients. Index access (`vim.lsp.config.x`) returns the resolved config, and assignment replaces the config instead of merging it. Since 0.11.0 (`doc/lsp.txt:1095-1155`, `doc/news-0.11.txt:276-277`).
- **`vim.lsp.enable(name)`** auto-attaches by `filetypes`, `root_markers` and `root_dir`. `enable=false` stops clients (`doc/lsp.txt:1157-1188`, `doc/news-0.11.txt:278`). A config activates when the filetype matches, `buftype` is empty or "help", and a root resolves (or `workspace_required=false`) (`doc/lsp.txt:216-227`).
- **`lsp/<name>.lua` discovery**: `api.nvim_get_runtime_file(('lsp/%s.lua'):format(name), true)` loads every match on 'runtimepath'. Each file must return a table, and the results are `tbl_deep_extend('force')`-merged (`lua/vim/lsp.lua:349-357`). The docs show the same file-based flow, with nvim-lspconfig as the place to copy examples from (`doc/lsp.txt:187-213`).
- **Merge order**, lowest to highest priority: `'*'` → all `lsp/<name>.lua` on rtp → all `after/lsp/<name>.lua` → `vim.lsp.config()` calls (`doc/lsp.txt:230-244`). In code, `tbl_deep_extend('force', _configs['*'], rtp_config, _configs[name])` (`lua/vim/lsp.lua:364-369`).
- **`root_markers` vs `root_dir`**:
  - `root_markers` is a priority-ordered list, and a nested list gives equal priority. It is ignored when `root_dir` is set (`doc/lsp.txt:951-972`).
  - `root_dir` is a string or `fun(bufnr, on_dir)`. The function form must call `on_dir`, or LSP does not attach, so it can skip buffers per buffer (`doc/lsp.txt:941-950`).
  - Priority control for `root_markers` was added in 0.12 (`doc/news-0.12.txt:223`).
- **Built-in `:lsp` command** (0.12+, `doc/news-0.12.txt:221`):
  - `:lsp enable|disable [config]` and `:lsp restart|stop [client]` (`doc/lsp.txt:147-174`).
  - Implemented in `lua/vim/_core/ex_cmd.lua:53-56,162-165`.
  - It has no `log` subcommand. The log path comes from `vim.lsp.log.get_filename()` (`doc/lsp.txt:2672`).
  - Verified: `exists(':lsp')` returns `2` on this nvim.
- **`:checkhealth vim.lsp`** lives in core (`lua/vim/lsp/health.lua`). It shows enabled configs and attached buffers (`doc/lsp.txt:56,197`, `doc/news-0.12.txt:261`).

## 2. What nvim-lspconfig still provides

- **Scope is data only.** The plugin "must not provide its own 'framework'. Any 'framework' or 'util' code must be upstreamed to Nvim core" (`nvim-lspconfig/CONTRIBUTING.md:10-12`).
- **Server configs**: 431 files in `nvim-lspconfig/lsp/` (`ls lsp | wc -l`), each a `vim.lsp.Config` table found by the core rtp lookup above (`nvim-lspconfig/README.md:11-12`). Only 3 of them `require('lspconfig…')` (`grep -l`).
- **Legacy framework is deprecated.**
  - `require('lspconfig')` / `.setup{}` is deprecated in favour of `vim.lsp.config`, and the module "will be dropped" (`nvim-lspconfig/README.md:9-10`, https://github.com/neovim/nvim-lspconfig/issues/3693).
  - The old `lua/lspconfig/configs/` are deprecated and will be removed (`nvim-lspconfig/README.md:13`).
  - Support for Nvim ≤0.10 is deprecated toward v3.0.0 (`nvim-lspconfig/plugin/lspconfig.lua:10-12`).
- **Commands are inert on this Neovim.**
  - `plugin/lspconfig.lua` returns early when `exists(':lsp') == 2` (`nvim-lspconfig/plugin/lspconfig.lua:6-8`), so `:LspInfo` / `:LspLog` / `:LspStart` / `:LspRestart` / `:LspStop` (`:18,20,49,72,112`) are never defined.
  - Verified headless with the plugin loaded (`vim.g.lspconfig == 1`): `exists(':LspInfo') exists(':LspLog') exists(':LspRestart')` returns `0 0 0`.
  - `:LspInfo` was only an alias for `:checkhealth vim.lsp` anyway (`:18`).
- **`:checkhealth lspconfig`** (`nvim-lspconfig/lua/lspconfig/health.lua`, 349 lines) targets the legacy framework. It requires `lspconfig.util` (`:5`) and points at `lspconfig-setup` (`:15`).

## 3. The `tsc` config (`nvim-lspconfig/lsp/tsc.lua`)

- **Size and imports**: 150 lines, about 50 of them a `---@brief` doc header (`:1-51`). No `require`. It uses only core APIs: `vim.system`, `vim.version.parse`, `vim.fs.root`, `vim.fs.joinpath`, `vim.lsp.rpc.start`.
- **History**: added 2026-08-12 (`033492ba`), then CodeLens (`bcf945ab`) and the `--lsp` binary check (`3fc5c454`), both 2026-08-17 (`git log -- lsp/tsc.lua`). There have been no changes since.
- **`cmd`** (`:95-98`): a function that starts `{ bin_cache[root_dir] or 'tsc', '--lsp', '--stdio' }` via `vim.lsp.rpc.start`.
- **`filetypes`** (`:99-104`): `javascript`, `javascriptreact`, `typescript`, `typescriptreact`.
- **`settings`** (`:71-93`): `['js/ts']` turns on all inlay hints plus references and implementations CodeLens.
- **`root_dir(bufnr, on_dir)`** (`:105-149`) has three pieces of non-trivial logic:
  - **Monorepo root**: the nearest lockfile among `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`, `bun.lockb` and `bun.lock` (equal priority), then `.git`, falling back to `getcwd()` (`:110-113,128`). The `has('nvim-0.11.3')` branch (`:112-113`) is dead on 0.13.
  - **Deno detection**: it does not attach when `deno.lock` is closer than the project root, or when `deno.json`/`deno.jsonc` is at least as close (`:115-126`).
  - **Binary version probe**: tries `<root>/node_modules/.bin/tsc`, then `tsc`, `<root>/node_modules/.bin/tsgo` and `tsgo` on `$PATH`. It runs `<bin> --version` synchronously and keeps the first with `major >= 7`, cached per root in module-local `bin_cache` (`:53-66,130-146`). If none qualifies, it warns and does not attach (`:148`).
- **Copy cost**: copy the file verbatim to `~/.config/nvim/lsp/tsc.lua` (optionally dropping the dead 0.11.3 branch and the doc header). No helper modules come along. Core picks it up through the same rtp lookup (`lua/vim/lsp.lua:349`), and `vim.lsp.enable("tsc")` keeps working unchanged.
- **Migration note**: `lua/plugins/nvim-lspconfig.lua` also holds the unrelated completion options and LspAttach autocmd. If that spec is deleted, its `config` body has to move to a non-plugin location (`init.lua` or similar).

## 4. Verdict: drop it (low-stakes either way)

On Neovim 0.13, nvim-lspconfig adds exactly one thing to this config: the data file `lsp/tsc.lua`. Its commands never register (`plugin/lspconfig.lua:6-8`), and core supplies `:lsp`, `:checkhealth vim.lsp`, config merging and root resolution (sections 1-2).

- **For dropping**:
  - One fewer pinned dependency.
  - 431 unused server configs leave 'runtimepath', and so leave the `lsp/*.lua` name scan used for completion (`lua/vim/lsp.lua:402`).
  - The copied file is self-contained, with zero lspconfig imports.
  - Upstream itself treats the configs as copy-able examples (`doc/lsp.txt:204-205`, `nvim-lspconfig/README.md:128`).
- **Against dropping**:
  - The user takes over maintenance of a young config. `tsc --lsp` only exists in TypeScript 7 (`lsp/tsc.lua:11-13`), and the config got a behavioural fix 5 days after it was added (`3fc5c454`). Future upstream fixes (new lockfile names, `tsgo` changes, settings keys) would have to be pulled by hand.
  - Adding more servers later means copying each one, or re-adding the plugin.
- **Keep it instead** if more servers are expected soon. The plugin costs little at runtime, since `lsp/*.lua` files only load when a config is resolved (`lua/vim/lsp.lua:349`).
