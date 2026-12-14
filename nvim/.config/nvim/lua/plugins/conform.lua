-- https://github.com/stevearc/conform.nvim/blob/master/doc/recipes.md#lazy-loading-with-lazynvim
return {
  'stevearc/conform.nvim',
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format({ async = true }, function(err)
          -- Leave visual mode after formatting a selection, like gq
          if not err and vim.startswith(vim.api.nvim_get_mode().mode:lower(), 'v') then
            vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'n', true)
          end
        end)
      end,
      mode = { 'n', 'v' },
      desc = '[F]ormat buffer',
    },
  },
  -- This will provide type hinting with LuaLS
  ---@module "conform"
  ---@type conform.setupOpts
  opts = {
    formatters_by_ft = {
      go = { 'gofmt' },
      lua = { 'stylua' },
      markdown = { 'oxfmt', 'injected' },
      json = { 'oxfmt' },
      jsonc = { 'oxfmt' },
      toml = { 'oxfmt' },
      yaml = { 'oxfmt' },

      -- Not astro: oxfmt returns it unchanged, so it falls back to astro's server
      html = { 'oxfmt' },
      css = { 'oxfmt' },
      less = { 'oxfmt' },
      scss = { 'oxfmt' },

      javascript = { 'oxfmt' },
      javascriptreact = { 'oxfmt' },
      typescript = { 'oxfmt' },
      typescriptreact = { 'oxfmt' },

      sh = { 'shfmt' },
      bash = { 'shfmt' },
    },
    default_format_opts = {
      lsp_format = 'fallback',
    },
    -- Customize formatters
    formatters = {
      shfmt = {
        -- shfmt ignores .editorconfig when it gets any formatting flag
        prepend_args = function(_, ctx)
          if vim.fs.root(ctx.dirname, '.editorconfig') then
            return {}
          end
          return { '-i', '2', '-ci', '-bn' }
        end,
      },
    },
  },
}
