return {
  'mason-org/mason-lspconfig.nvim',
  dependencies = {
    'mason-org/mason.nvim',
    'neovim/nvim-lspconfig',
    'saghen/blink.cmp',
  },
  opts = {
    ensure_installed = {
      'astro',
      'cssls',
      'elixirls',
      'gopls',
      'html',
      'jsonls',
      'lua_ls',
      'oxlint',
      'tailwindcss',
      'templ',
    },
    automatic_enable = {
      -- These servers only format, and conform already runs both tools
      exclude = { 'oxfmt', 'stylua' },
    },
  },
  init = function()
    vim.lsp.enable('tsc')

    local highlight_group = vim.api.nvim_create_augroup('lsp-highlight', { clear = true })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
        end

        local client = vim.lsp.get_client_by_id(event.data.client_id)

        map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
        map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
        map('<leader>gr', require('fzf-lua').lsp_references, '[G]oto [R]eferences')
        -- <C-t> jumps back
        map('<leader>gd', require('fzf-lua').lsp_definitions, '[G]oto [D]efinition')
        map('<leader>gi', require('fzf-lua').lsp_implementations, '[G]oto [I]mplementation')
        map('<leader>gt', require('fzf-lua').lsp_typedefs, '[G]oto [T]ype definition')

        -- Highlight the other uses of the symbol under the cursor while it rests there
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
          -- Another server may have set these up already
          vim.api.nvim_clear_autocmds({ group = highlight_group, buf = event.buf })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buf = event.buf,
            group = highlight_group,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buf = event.buf,
            group = highlight_group,
            callback = vim.lsp.buf.clear_references,
          })
        end
      end,
    })

    vim.api.nvim_create_autocmd('LspDetach', {
      group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
      callback = function(event)
        -- The detaching client is still listed here. Keep the highlights while
        -- another server provides them.
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = 'textDocument/documentHighlight' })) do
          if client.id ~= event.data.client_id then
            return
          end
        end
        vim.lsp.util.buf_clear_references(event.buf)
        vim.api.nvim_clear_autocmds({ group = highlight_group, buf = event.buf })
      end,
    })
  end,
}
