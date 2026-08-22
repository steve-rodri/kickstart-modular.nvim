local web = require 'custom.lspconfig.web'

local M = {}

M.setup = function()
  require('mason').setup()

  require('mason-tool-installer').setup {
    ensure_installed = {
      'css-lsp',
      'emmet-language-server',
      'lua_ls',
      'stylua',
      'tailwindcss-language-server',
    },
  }

  require('mason-lspconfig').setup {
    ensure_installed = {
      'lua_ls',
      'tailwindcss',
    },
  }

  vim.lsp.enable 'oxlint'

  web.setup()

  -- Configure Tailwind CSS LSP with enhanced class function support for cn/clsx
  vim.lsp.config('tailwindcss', {
    settings = {
      tailwindCSS = {
        classAttributes = {
          'class',
          'className',
          'contentContainerClassName',
        },
        classFunctions = {
          'tv',
          'tw',
          'twMerge',
          'twJoin',
          'tw\\.[a-z-]+',
          'clsx',
          'cva',
          'ctl',
          'cn',
        },
      },
    },
  })
end

return M
