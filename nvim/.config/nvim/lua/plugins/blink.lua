return {
  'saghen/blink.cmp',
  version = '1.*',
  dependencies = {
    'rafamadriz/friendly-snippets',
    'folke/lazydev.nvim',
    'moyiz/blink-emoji.nvim',
  },
  --- @module 'blink.cmp'
  --- @type blink.cmp.Config
  opts = {
    keymap = {
      -- <C-y> accepts; see `:help blink-cmp-config-keymap`
      preset = 'default',
    },

    appearance = {
      nerd_font_variant = 'mono',
    },

    completion = {
      -- Press <c-space> on a selected item to show its documentation
      documentation = { auto_show = false },
    },

    sources = {
      default = {
        'lsp',
        'buffer',
        'snippets',
        'path',
        'lazydev',
        'emoji',
      },
      providers = {
        snippets = {
          opts = {
            -- JS-related snippets add too many suggestions
            filter_snippets = function(filetype)
              return filetype == 'lua' or filetype == 'markdown'
            end,
          },
        },
        lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
        emoji = {
          module = 'blink-emoji',
          name = 'Emoji',
          score_offset = 15,
          -- The ':' trigger also fires on code such as ternaries, so limit it to prose
          should_show_items = function()
            return vim.tbl_contains({ 'gitcommit', 'markdown' }, vim.bo.filetype)
          end,
        },
      },
    },

    -- Downloads a prebuilt Rust matcher for the pinned tag (typo tolerance,
    -- frecency); falls back to Lua with a warning. See :h blink-cmp-config-fuzzy
    fuzzy = { implementation = 'prefer_rust_with_warning' },

    signature = { enabled = true },
  },
  opts_extend = { 'sources.default' },
}
