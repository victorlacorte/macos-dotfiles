return {
  'mason-org/mason-lspconfig.nvim',
  -- event = 'BufReadPost',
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

    local highlight_group = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = true })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
        end

        local client = vim.lsp.get_client_by_id(event.data.client_id)

        -- Rename the variable under your cursor.
        --  Most Language Servers support renaming across files, etc.
        map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

        -- Execute a code action, usually your cursor needs to be on top of an error
        -- or a suggestion from your LSP for this to activate.
        map('<leader>ca', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

        -- Find references for the word under your cursor.
        map('<leader>gr', require('fzf-lua').lsp_references, '[G]oto [R]eferences')

        -- Jump to the definition of the word under your cursor.
        --  This is where a variable was first declared, or where a function is defined, etc.
        --  To jump back, press <C-t>.

        map('<leader>gd', require('fzf-lua').lsp_definitions, '[G]oto [D]efinition')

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
      group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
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
