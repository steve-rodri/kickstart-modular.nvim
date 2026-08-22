local tsjs = { 'oxfmt', 'biome', 'biome-organize-imports', 'prettier', 'prettierd' }
-- local tsjs = { 'prettier', 'prettierd' }

-- Markup and stylesheets go through prettier only: oxfmt is JS-only, and biome
-- has no .astro parser. conform resolves prettier out of the project's
-- node_modules, so prettier-plugin-astro loads on its own.
local markup = { 'prettier', 'prettierd' }

return {
  { -- Autoformat
    'stevearc/conform.nvim',
    lazy = false,
    keys = {
      {
        '<leader>F',
        function()
          require('conform').format { async = true, lsp_fallback = true }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = true,

      default_format_opts = {
        lsp_format = 'fallback',
        stop_after_first = true,
      },

      format_on_save = {
        timeout_ms = 500,
        lsp_format = 'fallback',
      },

      formatters_by_ft = {
        lua = { 'stylua' },
        astro = markup,
        css = markup,
        scss = markup,
        html = markup,
        javascript = tsjs,
        javascriptreact = tsjs,
        typescript = tsjs,
        typescriptreact = tsjs,
        json = tsjs,
        markdown = function()
          local formatters = {}
          if tsjs then
            for _, v in ipairs(tsjs) do
              table.insert(formatters, v)
            end
          end
          table.insert(formatters, 1, 'mdslw')
          return formatters
        end,
        yaml = tsjs,
        sql = { 'sql-formatter' },
        sh = { 'beautysh' },
        zsh = { 'beautysh' },
        ['*'] = { 'codespell' },
      },

      formatters = {
        oxfmt = {
          require_cwd = true,
        },
        biome = {
          require_cwd = true,
        },
        ['biome-organize-imports'] = {
          require_cwd = true,
        },
        prettierd = {
          require_cwd = true,
        },
        prettier = {
          require_cwd = true,
        },
        codespell = {
          require_cwd = true,
        },
      },
    },
  },
}
-- vim: ts=2 sts=2 sw=2 et
