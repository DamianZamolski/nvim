As of 2026-12-25

# Alternatives to nvim-cmp for this config

Context: Neovim 0.13.0, lazy.nvim, nvim-lspconfig (`vim.lsp.enable("tsc")`), conform, telescope, nvim-treesitter `main`. The config has no completion plugin yet.

Sources: only primary ones. These are the local runtime docs under `/usr/share/nvim/runtime/doc/` (cited as `file:line *tag*`) and the official GitHub repos, read through `gh api` on 2026-12-25. Activity dates are commit dates on the default branch.

## 1. Built-in completion (Neovim 0.13)

### Pieces

- **`vim.lsp.completion.enable(true, client_id, bufnr, opts)`**
  - Source: `lsp.txt:2224-2305` `*lsp-completion*` `*vim.lsp.completion.enable()*`.
  - Opts:
    - `autotrigger` (default false) triggers on the server's `triggerCharacters` only.
    - `convert(item)` maps an LSP item to `complete-items`.
    - `cmp` is a comparator that sorts the items merged from all servers. It was added in 0.12 (`news-0.12.txt:215`).
    - `commit_characters` (default true).
  - Effects:
    - With `'completeopt'` containing `popup`, a documentation preview comes from `completionItem/resolve`.
    - `<C-y>` applies side effects: snippet expansion, `additionalTextEdits` (auto-imports) and commands. This works whether the menu came from autotrigger, `'omnifunc'` or `vim.lsp.completion.get()`. The CompleteDone handler is registered by `enable()` (`runtime/lua/vim/lsp/completion.lua:1074-1081`).
  - Every-keystroke triggering is not built into `enable()`. The docs suggest two ways: widen `triggerCharacters` on `LspAttach`, or call `get()` from `InsertCharPre` (`lsp.txt:2251-2259` `*lsp-autocompletion*`). The ready-made `LspAttach` example is at `lsp.txt:296-334` `*lsp-attach*`.
- **`vim.lsp.completion.get({client_id=…})`** triggers completion manually, for example from `<C-space>` (`lsp.txt:2307-2325`). The `client_id` filter is new in 0.13 (`news.txt:365-366`).
- **LSP sets `'omnifunc'` by default.** It becomes `vim.lsp.omnifunc` on attach (`lsp.txt:113` BUFFER-LOCAL DEFAULTS; `runtime/lua/vim/lsp.lua:866-868`).
- **New in 0.13 (`news.txt`):**
  - The `CompletionItem.preselect` field is honoured when `'completeopt'` has `preselect` (`news.txt:330-331`).
  - `CompletionList.applyKind` is supported (`news.txt:334-337`).
  - A dynamically registered `completionProvider` is supported (`news.txt:338-342`).
  - `commitCharacters` now work (`news.txt:353-356`).
  - The `complete-items` field `commit_chars` is new (`news.txt:293-294`).
  - Nested snippets are supported (`news.txt:352`).
  - `'completeopt'` has a new `pathopt` value (`news.txt:456`).
- **`'autocomplete'`** was added in 0.12 (`news-0.12.txt:306`). It shows the `ins-completion` menu as you type, drawing from the `'complete'` sources (`options.txt:807-811` `*'autocomplete'*`; `insert.txt:1133-1170` `*ins-autocompletion*`).
  - `'autocompletedelay'` defaults to 0 (`options.txt:813-818`).
  - `'autocompletetimeout'` defaults to 80. It controls a decaying, time-sliced budget per source. Sources `F` and `o` get up to about 1s, and the docs name "LSP servers" as the reason (`options.txt:820-832`).
  - A sample setup is at `insert.txt` `*ins-autocompletion-example*`.
- **`'complete'` gained new flags in 0.12** (`news-0.12.txt:309-313`; `options.txt:1586-1651` `*'complete'*`):
  - `F{func}`, `F` (`'completefunc'`) and `o` (`'omnifunc'`).
  - A per-source cap written `{flag}^N`, e.g. `.^5`.
  - The default is `.,w,b,u,t`.
- **`'completeopt'`** (`options.txt:1674-1768` `*'completeopt'*`):
  - The Nvim default is `menu,popup` (`vim_diff.txt:50`).
  - Values: `fuzzy` (0.11, `news-0.11.txt:308`), `longest`, `menu`, `menuone`, `nearest` (0.12), `noinsert`, `noselect`, `nosort`, `pathopt` (0.13), `popup`, `preinsert` (0.11), `preselect` (0.13) and `preview`.
  - When `'autocomplete'` is on, only `fuzzy`, `longest`, `popup`, `preinsert`, `preselect` and `preview` have an effect (`options.txt:1764-1765`).
- **Popup menu styling.** 0.12 added `'pumborder'` and `'pummaxwidth'` (`news-0.12.txt:324,327`).
- **Snippets.** `vim.snippet.expand()` and `jump()` handle LSP-syntax snippets (`lua.txt:5292-5340` `*vim.snippet*`).
- **Signature help.** It is manual: `<C-s>` in Insert mode calls `vim.lsp.buf.signature_help()` (`lsp.txt:86`).
- **Inline (ghost) completion.** `vim.lsp.inline_completion` was added in 0.12, e.g. for Copilot (`lsp.txt:2501` `*lsp-inline_completion*`; `news-0.12.txt:218-220`).
- **Command-line autocompletion.** `wildtrigger()` with `wildmode=noselect:lastused,full` and `wildoptions=pum` (`cmdline.txt:1335-1352` `*cmdline-autocompletion*`; `news-0.12.txt:430`).

### What it lacks compared with a plugin

- **No snippet source.** `vim.snippet` only expands snippets the LSP sends. Nothing loads friendly-snippets or user snippet files into the menu.
- **No automatic signature help.** It is `<C-s>` only.
- **No typo-tolerant or frecency ranking.** You get `matchfuzzy()` through `completeopt+=fuzzy`, and `nearest` for buffer words.
- **No built-in path source mixed into the LSP menu.**
  - Mixing sources is possible: `'autocomplete'` with `complete=o,.,w,b` should merge LSP (through omnifunc) with buffer words. This is my inference from `'complete'` `o` and the LSP default `'omnifunc'`. No single doc example shows it, and I did not test it.
  - With `vim.lsp.completion.enable(... autotrigger)` alone, the menu is LSP-only and appears only on trigger characters.
- **Docs window.** You get the `popup` preview window only. There is no separate styled docs float with scrolling maps.
- **Limited UI customisation.** You get `convert`, `'completeitemalign'` (`options.txt:1664`), `'pumborder'` and the highlight groups. There is no component-based rendering.

Setup cost: about 10 lines in an `LspAttach` autocmd, plus `'completeopt'` and optionally `'autocomplete'`. No dependency.

## 2. blink.cmp (saghen/blink.cmp)

- **Activity.**
  - Latest commit on `main`: 2026-12-22 (`fix(cmdline): skip filename modifiers detection in input() prompts (#2698)`).
  - Latest release: **v1.10.2, 2026-04-04** (https://github.com/saghen/blink.cmp/releases/tag/v1.10.2). Before it came v1.10.0 on 2026-03-14 and v1.9.0 on 2026-02-03.
  - The `v1` branch last moved on 2026-10-28.
  - 6.7k stars, 112 open issues.
- **Status: v2 is in development on `main`.** The README warns: "V2 is under active development with many breaking changes. Consider staying on stable by using `branch = 'v1'` or `version = "1.*"`" (https://github.com/saghen/blink.cmp/blob/main/README.md).
  - v2 requires Neovim 0.12+ and the new dependency `saghen/blink.lib`.
  - The build becomes `require('blink.cmp').build():pwait()`.
  - `fuzzy.prebuilt_binaries` is removed and keymaps become buffer-local (https://github.com/saghen/blink.cmp/blob/main/UPGRADE.md).
  - Goals are tracked in the open issue #1059 "Goals for v2" (https://github.com/saghen/blink.cmp/issues/1059).
- **Minimum Neovim.** v1 needs 0.10+ (https://github.com/saghen/blink.cmp/blob/v1/doc/installation.md). v2 needs 0.12+ (https://github.com/saghen/blink.cmp/blob/main/doc/installation.md).
- **Fuzzy matcher: frizbee** (https://github.com/saghen/blink.cmp/blob/v1/doc/configuration/fuzzy.md).
  - It is a SIMD Rust matcher that the docs describe as "~6x the performance of fzf while ignoring typos".
  - Prebuilt binaries download automatically when you are on a release tag. They exist for Linux glibc/musl x86_64 and aarch64, Android aarch64, macOS, Windows, FreeBSD and OpenBSD.
  - The other options are `cargo build --release` or the Lua implementation.
  - `fuzzy.implementation` accepts `prefer_rust_with_warning` (the v1 default), `prefer_rust`, `rust` or `lua`.
  - The Rust-only extras are full unicode support, best-match sorting, speed on lists over 10k items, typo resistance, a proximity bonus and frecency.
- **Features** (https://github.com/saghen/blink.cmp/blob/v1/doc/index.md):
  - The docs claim "Updates on every keystroke (0.5-4ms async, single core)".
  - LSP, buffer, path and snippets sources are built in.
  - Auto-brackets use semantic tokens.
  - Ghost text.
  - LSP prefetching.
  - Cmdline completion, enabled by default and matching built-in behaviour (https://github.com/saghen/blink.cmp/blob/v1/doc/modes/cmdline.md).
  - Terminal-mode completion.
- **Snippets.** The default engine is `vim.snippet`. friendly-snippets loads automatically when installed, along with `~/.config/nvim/snippets/`. LuaSnip, mini.snippets and vsnip are also supported (https://github.com/saghen/blink.cmp/blob/v1/doc/configuration/snippets.md).
- **Signature help** is "experimental" and opt-in. It shows automatically on LSP trigger characters, and `<C-k>` toggles it (https://github.com/saghen/blink.cmp/blob/v1/doc/configuration/signature.md).
- **nvim-cmp sources** run through `saghen/blink.compat` (https://github.com/saghen/blink.compat).
  - It "will work for most nvim-cmp completion sources", but triggering can differ because blink has no keyword patterns.
  - Use compat `2.*` with blink `1.*`.
  - Its last commit is 2025-05-28 (v2.5.0, 2025-03-18).
- **LSP capabilities.** On 0.11+ with `vim.lsp.config`, "you may skip this step" (v1 installation.md).
- **lazy.nvim spec (v1)**, trimmed from the v1 installation.md:

```lua
{
  "saghen/blink.cmp",
  dependencies = { "rafamadriz/friendly-snippets" },
  version = "1.*",
  opts = {
    keymap = { preset = "default" },
    completion = { documentation = { auto_show = false } },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
```

- **Tradeoffs.**
  - It brings the most features with the least config.
  - It ships a native binary, downloaded or built from source.
  - The v1 to v2 migration is coming: pin `1.*` now and migrate later, with blink.lib and a new build hook.
  - Stable releases have paused since April 2026 while v2 lands.

## 3. mini.completion (nvim-mini/mini.nvim, formerly echasnovski/mini.nvim)

- **Activity.**
  - The repo now lives at `nvim-mini/mini.nvim`. `echasnovski/mini.nvim` redirects there through the GitHub API.
  - Latest commit: 2026-12-24.
  - Latest release: **v0.19.0, 2026-12-17**.
  - The last change to `lua/mini/completion.lua` was on 2026-11-06.
  - The module also ships standalone as `nvim-mini/mini.completion`.
- **Minimum Neovim.** mini.nvim targets "version 0.10 and higher" (https://github.com/nvim-mini/mini.nvim/blob/main/README.md). Kind highlighting needs 0.11 or newer.
- **Features** (https://github.com/nvim-mini/mini.nvim/blob/main/readmes/mini-completion.md, https://github.com/nvim-mini/mini.nvim/blob/main/doc/mini-completion.txt):
  - Two-stage chain: LSP first, through `completefunc` or `omnifunc`. If that yields nothing, a fallback runs, by default `<C-n>`, the built-in `ins-completion`.
  - Supports `additionalTextEdits` and snippet items.
  - Automatic floating windows for item info (`completionItem/resolve`) and **signature help**, with the active parameter highlighted and `<C-f>`/`<C-b>` scrolling.
  - Debounced, with `delay = { completion = 100, info = 100, signature = 50 }`.
  - Fuzzy filtering runs through `matchfuzzy()` when `'completeopt'` has `fuzzy` (`filtersort = 'fuzzy'`).
  - On setup it sets `completeopt=menuone,noselect`. It recommends `complete=.,w,b,kspell` because the `t` flag causes visible lag.
- **What it does not do**, by its own docs: "Many configurable sources" and automatic `<CR>`/`<Tab>` mappings.
- **Snippets.** It prefers `mini.snippets` when that is enabled and otherwise falls back to `vim.snippet.expand()`. mini.snippets has no bundled collection, but it can load friendly-snippets (https://github.com/nvim-mini/mini.nvim/blob/main/readmes/mini-snippets.md).
- **Performance.** Pure Lua drives the native popup menu with a debounce. Nothing is native.
- **lazy.nvim spec.** Use `{ 'nvim-mini/mini.completion', version = false }` and call `require('mini.completion').setup()`.
- **Tradeoffs.**
  - Small and stable, and it uses the native popup menu.
  - Automatic signature help and an info window come included.
  - Sources are limited to LSP plus built-in fallback. There is no cmdline UI.

## 4. Other engines

| Engine | Last commit | Status | Min Nvim | Notes |
|---|---|---|---|---|
| **coq_nvim** (ms-jpq/coq_nvim, branch `coq`) | 2026-12-09 | Active (100+ commits in 2026). No releases or tags. | v2 needs 0.12; older versions fall back to v1 (`lua/coq/init.lua:1-3`) | v2 is a 2026 rewrite to "multi-threaded lua" with per-source LuaJIT threads and no debounce (https://github.com/ms-jpq/coq_nvim/blob/coq/docs/V2.md). Opt out with `vim.g.coq_v1 = true`. v1 is the Python path and needs Python ≥3.8.2 plus python3-venv (`coq/__main__.py:30,103`). In v2, `lsp_ensure_capabilities` is a no-op on 0.12 (`lua/coq/transition.lua`). Has 9000+ snippets through `coq.artifacts`. Its own config DSL (`vim.g.coq_settings`). Solo maintainer, 191 open issues. |
| **magazine.nvim** (iguanacucumber) | 2025-03-25 | **Archived** | n/a | A "beta" nvim-cmp that merged pending upstream PRs. Its README says it does not aim to replace nvim-cmp (https://github.com/iguanacucumber/magazine.nvim). |
| **epo.nvim** (nvimdev) | 2024-06-05 | **Archived** | "Needs neovim nightly" (2024) | A minimal LSP plus `vim.snippet` engine built on native completion (https://github.com/nvimdev/epo.nvim). |
| **nvim-ix + nvim-cmp-kit** (hrsh7th) | ix 2026-01-19, kit 2026-10-28 | Experimental, from nvim-cmp's author | not stated | The README warns: "The API is not yet stable … may stop working without notice". ix is the UI and kit is the core engine (https://github.com/hrsh7th/nvim-ix). |
| **ddc.vim** (Shougo) | 2026-11-28 (tag v10.3.0) | Active | Nvim 0.10+ or Vim 9.1.0448+ | Requires Deno 2.3+ and denops.vim v8+. A heavy framework where you assemble sources yourself (https://github.com/Shougo/ddc.vim). |

## 5. nvim-cmp itself (hrsh7th/nvim-cmp)

- **Activity.**
  - Latest commit: 2026-11-05. It was a batch of four perf PRs, among them #2246, merged by hrsh7th.
  - Commits in 2026: 13, spread over January, March, July and November, with merges by hrsh7th and wsdjeg.
  - Commits in 2025: 29.
  - The only release is v0.0.2 (2025-01-07), part of the luarocks automation.
  - 9.5k stars, 311 open issues.
- **Status.** It is maintained but slow-moving. The README says "This is my hobby project" and "don't expect a fix unless you provide minimal configuration and steps to reproduce" (https://github.com/hrsh7th/nvim-cmp/blob/main/README.md).
- **Minimum Neovim.** In practice 0.7+. This is my inference: `plugin/cmp.lua:6-8` refuses to load without `nvim_create_autocmd`, which arrived in 0.7.
- **Snippets.** On Neovim ≥0.10 the default expander is `vim.snippet.expand` (`lua/cmp/config/default.lua:33-39`). The README still marks the setting "REQUIRED".
- **Sources.** All are external plugins (`cmp-nvim-lsp`, `cmp-buffer`, `cmp-path`, `cmp-cmdline`, and so on). It needs `cmp_nvim_lsp.default_capabilities()`.
- **Performance.** blink's docs cite nvim-cmp's "default debounce of 60ms with 2-50ms hitches" (https://github.com/saghen/blink.cmp/blob/v1/doc/index.md). That is a competitor's claim. The November 2026 perf PRs target exactly this.

## Comparison

| | Built-in (0.13) | blink.cmp v1 | mini.completion | coq_nvim v2 | nvim-cmp |
|---|---|---|---|---|---|
| Last activity | ships with Nvim | 2026-12-22 (v1.10.2 2026-04-04) | 2026-12-24 (v0.19.0 2026-12-17) | 2026-12-09 | 2026-11-05 |
| Min Nvim | 0.12 for `'autocomplete'`; 0.11 for `vim.lsp.completion` + fuzzy | 0.10 (v2: 0.12) | 0.10 | 0.12 (v1 fallback older) | ~0.7 |
| Engine | C `ins-completion` + Lua LSP glue | Lua + Rust frizbee (Lua fallback) | Lua over native pmenu | multi-threaded Lua | Lua |
| Trigger | LSP trigger chars, or every key via `'autocomplete'` | every key, async | debounced 100ms | every key | debounced |
| Sources | `'complete'` flags + LSP omnifunc | lsp, path, snippets, buffer, cmdline, term + community + blink.compat | LSP → built-in fallback | LSP, buffers, paths, tags, treesitter, tmux, snippets, 3p | all external |
| Snippets | LSP via `vim.snippet` | `vim.snippet` + friendly-snippets; LuaSnip / mini.snippets | mini.snippets or `vim.snippet` | own engine + 9000 snippets | any engine |
| Signature help | manual `<C-s>` | auto, experimental, opt-in | auto | not checked | external plugin |
| Docs window | `popup` preview | own float | own float | preview | own float |
| Fuzzy | `matchfuzzy` (`completeopt+=fuzzy`) | typo-tolerant + frecency + proximity | `matchfuzzy` if `fuzzy` set | own ranking | fzf-style |
| Setup cost | ~10 lines, 0 deps | 1 spec + binary download | 1 spec + `setup()` | spec + `coq_settings` DSL | core + 3-5 source plugins + mappings |
| Risk | features land per Nvim release | v2 breaking migration pending | low | v2 rewrite is new (mid-2026) | slow maintenance |

## Recommendation for this config

1. **Start with built-in.** On 0.13 an `LspAttach` autocmd can call `vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })` with `completeopt = "menuone,noselect,popup,fuzzy"`. That gives LSP completion, auto-imports, LSP snippet expansion and a docs preview with zero plugins. It matches the minimalist style of a config that already uses `vim.lsp.enable`.
2. **For menus on every keystroke that include buffer words**, try `'autocomplete'` with `complete=o,.^5,w^5,b^5`. Keep `enable()` so that `<C-y>` side effects still apply. Merging `o` with buffer sources is my inference and untested here.
3. **Add a plugin only when a concrete gap bites**: auto signature help, a friendly-snippets source, path completion, or typo-tolerant ranking.
   - **mini.completion** if you want a small, native-pmenu feel plus auto signature help and an info window.
   - **blink.cmp, pinned to `version = "1.*"`**, if you want batteries included (cmdline, snippets, path, frecency). Expect a v2 migration later, which adds blink.lib and a build hook.
4. **Avoid starting fresh on nvim-cmp, its forks, or epo.** The forks are archived, and nvim-cmp means many plugins and slow upstream.
5. **The choice is taste in the end.** Picking between mini.completion and blink.cmp is mostly UI and feature appetite. coq_nvim is viable but has its own DSL and a brand-new v2 core.
