-- mason-lspconfig enables whatever mason has installed, so the html, css and
-- astro servers need no wiring here. Emmet is the exception: astro is not in
-- its default filetypes, and astro is where most of our markup lives.
local M = {}

-- Filetypes where we author HTML markup. Shared with the html-css plugin spec.
M.markup_filetypes = {
  'astro',
  'blade',
  'html',
  'htmldjango',
  'javascriptreact',
  'php',
  'svelte',
  'typescriptreact',
  'vue',
}

-- Emmet earns its keep in stylesheets too, not just in markup.
local emmet_filetypes = vim.list_extend({ 'css', 'less', 'sass', 'scss' }, M.markup_filetypes)

M.setup = function()
  vim.lsp.config('emmet_language_server', { filetypes = emmet_filetypes })
end

return M
