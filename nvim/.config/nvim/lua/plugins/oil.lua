local detail = false

return {
  'stevearc/oil.nvim',
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {
    view_options = {
      show_hidden = true,
    },
    -- Buffer-local to oil buffers. Based on the "Toggle file detail view"
    -- recipe in oil's doc/recipes.md.
    keymaps = {
      ['gd'] = {
        desc = 'Toggle file detail view',
        callback = function()
          -- oil refuses to change columns while the buffer has unsaved edits;
          -- bail out early so `detail` stays in sync with what is shown
          if vim.bo.modified then
            vim.notify('Save or discard oil changes before toggling details', vim.log.levels.WARN)
            return
          end
          detail = not detail
          if detail then
            require('oil').set_columns({ 'icon', 'permissions', 'size', 'mtime' })
          else
            require('oil').set_columns({ 'icon' })
          end
        end,
      },
    },
  },
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  -- `keys` would otherwise make this lazy, and oil must load at startup to
  -- take over directory buffers (e.g. `nvim .`).
  lazy = false,
  keys = {
    { '<leader>pv', '<cmd>Oil<CR>', desc = 'Open file view' },
  },
}
