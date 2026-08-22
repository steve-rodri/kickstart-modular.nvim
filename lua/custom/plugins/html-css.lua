local web = require 'custom.lspconfig.web'

-- CSS Intellisense for markup: completes class and id names out of the
-- stylesheets a project actually loads, which is what makes a framework like
-- Bootstrap workable without keeping the docs open in a browser. It runs as a
-- real LSP, so the existing `nvim_lsp` cmp source picks it up for free.

-- `enable_on` is matched against the file *extension*, not the filetype.
local markup_extensions = { 'astro', 'html', 'jsx', 'php', 'svelte', 'tsx', 'vue' }

-- Where a project is likely to keep hand-written CSS. Deliberately not a whole
-- tree walk: node_modules and dist would swamp the completion list.
local style_dirs = { 'src', 'styles', 'assets', 'css', 'public' }

-- Unminified first: `gd` on a class then lands on a readable rule.
local function bootstrap_css(root)
  local dist = root .. '/node_modules/bootstrap/dist/css/'
  for _, name in ipairs { 'bootstrap.css', 'bootstrap.min.css' } do
    if vim.uv.fs_stat(dist .. name) then
      return dist .. name
    end
  end
end

local function project_style_sheets(root)
  local sheets = {}

  local bootstrap = bootstrap_css(root)
  if bootstrap then
    sheets[#sheets + 1] = bootstrap
  end

  for _, dir in ipairs(style_dirs) do
    vim.list_extend(sheets, vim.fn.globpath(root .. '/' .. dir, '**/*.css', false, true))
  end

  return sheets
end

-- The plugin finds the class attribute by asking treesitter for a node in the
-- `html` tree. An `.astro` buffer has no html tree — the astro grammar parses
-- the markup itself — and asking for one is worse than useless: `get_parser`
-- caches a single parser per buffer, so the failed html request evicts the
-- astro parser and the buffer stops resolving nodes at all. Astro names the
-- node `attribute` just like html does, so send those lookups to the buffer's
-- own tree and never let the html request through.
local function keep_astro_on_its_own_tree()
  local get_node = vim.treesitter.get_node

  vim.treesitter.get_node = function(o)
    if not o or o.lang ~= 'html' or vim.bo[o.bufnr or 0].filetype ~= 'astro' then
      return get_node(o)
    end

    local astro = vim.deepcopy(o)
    astro.lang = nil
    return get_node(astro)
  end
end

-- The plugin's css query tests the whole `selectors` node against an anchored
-- pattern, so a grouped rule like `.container, .container-fluid, .container-sm`
-- fails the `$` and every selector in the group is dropped — 306 of Bootstrap's
-- classes, including the containers and the whole gutter scale. Dropping the
-- anchor recovers them. Asserted rather than silently skipped, so an upstream
-- rewrite of the query surfaces as an error instead of quietly halving results.
local anchored_selector = '"^[.][a-zA-Z0-9_-]+$"'

local function match_grouped_selectors()
  local css = require 'html-css.parsers.css'
  local patched, count = css.query:gsub(vim.pesc(anchored_selector), '"^[.][a-zA-Z0-9_-]+"')

  assert(count > 0, 'nvim-html-css: css query no longer contains the anchored class predicate')
  css.query = patched
end

-- Stylesheets are resolved per project rather than hard-coded, so switching
-- projects switches the completion set. The plugin deep-copies its options at
-- setup, hence a fresh setup rather than a mutation.
local function apply(opts)
  require('html-css').setup(vim.tbl_deep_extend('force', opts, {
    style_sheets = project_style_sheets(vim.uv.cwd()),
  }))

  -- setup() turns `exrc` on to read a project-local `.nvim.lua`. We configure
  -- the plugin from here instead, so put the option back.
  vim.opt.exrc = false
end

return {
  'Jezda1337/nvim-html-css',
  main = 'html-css',
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  ft = web.markup_filetypes,
  opts = {
    enable_on = markup_extensions,
    handlers = {
      -- `gd` on a class jumps to the rule that defines it; `K` shows the
      -- declarations. Same keys the LSP keymaps already use.
      definition = { bind = 'gd' },
      hover = { bind = 'K', wrap = true, border = 'rounded', position = 'cursor' },
    },
    documentation = { auto_show = true },
    peek = {
      enabled = true,
      border = 'rounded',
      position = 'center',
      width = 0.6,
      height = 0.6,
      focus = true,
      style = 'minimal',
    },
    style_sheets = {},
  },
  config = function(_, opts)
    keep_astro_on_its_own_tree()
    match_grouped_selectors()
    apply(opts)

    vim.api.nvim_create_autocmd('DirChanged', {
      group = vim.api.nvim_create_augroup('html-css-project', { clear = true }),
      callback = function()
        apply(opts)
      end,
      desc = 'Re-scan project stylesheets for html-css',
    })
  end,
}
