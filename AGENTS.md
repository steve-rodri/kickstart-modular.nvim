# AGENTS GUIDE

## Project Snapshot
- **Type**: Modular Neovim configuration (forked from `kickstart.nvim`, managed with [`lazy.nvim`](https://github.com/folke/lazy.nvim)).
- **Entry point**: `init.lua` loads options, keymaps, autocommands, then installs/configures plugins via `lazy-bootstrap.lua`, `lazy-opts.lua`, and `lazy-plugins.lua`.
- **Code style**: 2-space indentation, Unix newlines, managed by `.stylua.toml`.
- **Plugin layering**:
  - `lua/kickstart/plugins/` mirrors upstream kickstart modules (baseline functionality).
  - `lua/custom/**` holds all local extensions (plugins, telescope, treesitter, debugging, completion, LSP, etc.).

## Repository Layout
| Path | Purpose |
| --- | --- |
| `init.lua` | Sets leaders, toggles Nerd Font support, loads core modules in order.
| `lua/options.lua` | Default UI/editor settings (`vim.opt`).
| `lua/keymaps.lua` | Base keymaps (read before changing bindings elsewhere).
| `lua/autocommands.lua` | Global autocommands (filetype overrides for Ruby/Blade, yank highlight, etc.).
| `lua/lazy-bootstrap.lua` | Ensures `lazy.nvim` is installed.
| `lua/lazy-opts.lua` | UI settings for Lazy (icon set depends on Nerd Font availability).
| `lua/lazy-plugins.lua` | Single place that enumerates all plugin specs (mix of kickstart + custom modules). Comment/uncomment entries here to toggle features.
| `lua/kickstart/plugins/*.lua` | Canonical plugin specs from kickstart (cmp, lspconfig, treesitter, telescope, etc.).
| `lua/custom/plugins/*.lua` | Repository-specific plugin specs (Avante, bufferline, cmdline enhancements, file operations, etc.). Each file returns a Lazy spec table.
| `lua/custom/lspconfig/**` | Extra LSP server config, keymaps, and autocommands layered on top of base kickstart settings.
| `lua/custom/treesitter/**` | Treesitter opts, parser config, keymaps, and textobjects.
| `lua/custom/completion/**` | Advanced `nvim-cmp` configuration (dependencies, mappings, utilities).
| `lua/custom/debug/**` | DAP adapters/configs/UI helpers; `debug/keymaps.lua` supplements debugger keymaps.
| `lua/custom/telescope/**` | Telescope defaults, dependencies, and keymaps.
| `lua/custom/nui-components/**` | NUI-based Spectre UI components.
| `doc/kickstart.txt` | Help doc derived from kickstart; useful reference for behaviour.
| `.stylua.toml` | Formatting config used locally and in CI (Stylua).
| `.github/workflows/stylua.yml` | CI check (only runs upstream, but reflects expected formatter command).
| `lazy-lock.json` | Locked plugin commit SHAs—update via `:Lazy sync`/`:Lazy update`.

## Environment & Prerequisites
- Install Neovim (latest stable or nightly). See `README.md` for OS-specific guidance.
- System packages expected: `git`, `make`, `unzip`, a C compiler (`gcc`/`clang`), `ripgrep`, and clipboard provider (`xclip`, `xsel`, or platform equivalent).
- Fonts: Nerd Font recommended; `vim.g.have_nerd_font` defaults to `true` in `init.lua`. Set to `false` if your terminal lacks nerd glyphs.
- Language-specific tooling (install only what you need):
  - Node/npm for TypeScript/JavaScript (required by formatters like `oxfmt`, `biome`, `prettier`, `prettierd`).
  - Go toolchain for Go development (DAP adapter, LSP).
  - Others as needed per plugin (check plugin specs under `lua/custom/plugins`).
- AI/LLM tools (Avante, Copilot, Supermaven) expect relevant API keys in environment variables (`OPENAI_API_KEY`, `GROQ_API_KEY`, etc.).

## Daily Commands & Workflows
| Task | Command/Action | Notes |
| --- | --- | --- |
| Launch config | `nvim` | First launch installs plugins via Lazy; watch prompts for missing deps.
| Sync/update plugins | Inside Neovim: `:Lazy sync` (or `:Lazy update`) | Respect `lazy-lock.json`; commit updates intentionally.
| Inspect plugin status | `:Lazy` | Shows installs/updates/errors.
| Manage LSP/DAP tools | `:Mason`, `:MasonInstall <pkg>` | Kickstart modules leverage Mason for language servers, linters, DAP adapters.
| Check overall health | `:checkhealth` | Good sanity check after changing native dependencies.
| Run formatters manually | `:ConformInfo` / `:lua require('conform').format()` | Autoformat is bound to `<leader>F` and runs on save (see `kickstart/plugins/conform.lua`).
| Telescope usage | `<leader>sf`, `<leader>sg`, etc. | Keymaps defined in kickstart/custom telescope modules.
| DAP | `lua/custom/debug/**` defines adapters; keymaps in `debug/keymaps.lua`. Use `:lua require('dap').continue()` or configured mappings.

### Formatting & Linting
- **Stylua** is the canonical formatter for Lua:
  - Local: `stylua .`
  - CI: `.github/workflows/stylua.yml` runs `stylua --check .`.
  - Config: `.stylua.toml` (2-space indent, 160 column width, Unix endings, auto single quotes).
- **Conform.nvim** handles buffer formatting:
  - Default `<leader>F` triggers async format with fallback to LSP.
  - Autoformat on save is enabled (500 ms timeout, LSP fallback).
  - Filetype formatter map set in `kickstart/plugins/conform.lua` (`tsjs` stack for JS/TS/JSON/YAML, `mdslw` prioritized for Markdown, `beautysh` for shells, `sql-formatter`, `codespell` fallback for all files).
  - Many formatters have `require_cwd = true`; ensure the relevant tool is installed in the project root (e.g., `npm install -D oxfmt prettier prettierd biome`).

## Code Organization & Patterns
- Each plugin module returns a Lazy spec table; follow existing style (table literal with plugin string, optional `dependencies`, `opts`, `config`, etc.).
- Keep shared logic in `lua/utils` (currently `fn.lua`) when you need reusable helpers.
- Extend core behaviour via `lua/custom/**` rather than editing `kickstart` modules unless necessary. This keeps upstream updates easier to merge.
- `lazy-plugins.lua` is the single aggregation point—new modules must be required there to load.
- `custom` subdirectories mirror feature areas:
  - `completion/` organizes cmp dependencies, mappings, and utilities (review before changing cmp behaviour).
  - `debug/` splits adapters (e.g., `vscode_js`, `go`), configs (`configs/js.lua`), UI, and keymaps.
  - `treesitter/` splits opts, parser definitions, textobjects (select/move/swap/lsp_interop) for clarity.
  - `nui-components/spectre/` contains custom UI components powering the Spectre interface.

## Testing / Validation Strategy
- No automated unit tests; rely on manual Neovim startup and health checks.
- Before submitting changes, run:
  1. `stylua .` (ensures Lua style compliance).
  2. `nvim --headless "+Lazy sync" +qa` (optional quick check to ensure plugin specs are valid and installable).
  3. `nvim --headless "+checkhealth" +qa` when touching native dependencies or formatters (helps surface missing system binaries).

## Gotchas & Tips
- `vim.g.have_nerd_font` default is `true`. If you lack Nerd Font icons, set to `false` in `init.lua` to fall back to Unicode icons defined in `lazy-opts.lua`.
- `tsjs` formatter list in `kickstart/plugins/conform.lua` is shared across multiple filetypes. Keep `tsjs` table definitions synchronized when editing.
- `conform` sets `['*'] = { 'codespell' }`. Ensure `codespell` binary exists or remove it to avoid errors on save.
- Avante provider config (`custom/plugins/avante.lua`) defaults to Groq for cursor applying. Missing API keys will cause runtime errors when activating Avante features.
- `custom/plugins/file-operations.lua` depends on `neo-tree` (already included). Do not remove `neo-tree` without adjusting this module.
- Some plugin modules are already present but commented out in `lazy-plugins.lua` (e.g., `custom.plugins.catppuccin`, `custom.plugins.lualine`, `custom.plugins.persistence`). Uncomment to enable, then configure inside respective files.
- `lazy-lock.json` pins plugin SHAs. If you update plugins, run `:Lazy sync`, review diffs in lockfile, and commit intentionally.
- GitHub Actions workflow runs only in upstream repo (`if: github.repository == 'nvim-lua/kickstart.nvim'`). Local forks wont have CI enforcement—run Stylua locally.

## When Adding Features
1. Decide whether change belongs in `kickstart` (core) or `custom` (local). Prefer `custom` and require it from `lazy-plugins.lua`.
2. Follow existing module patterns (return table, document dependencies, keep configuration close to spec).
3. Update documentation (`README.md`, `doc/kickstart.txt`) if behaviour changes significantly.
4. Run Stylua + manual Neovim smoke test before shipping.
