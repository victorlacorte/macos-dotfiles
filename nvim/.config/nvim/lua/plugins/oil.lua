local detail = false

return {
  'stevearc/oil.nvim',
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {
    view_options = {
      show_hidden = true,
    },
  },
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  -- `keys` would otherwise make this lazy, and oil must load at startup to
  -- take over directory buffers (e.g. `nvim .`).
  lazy = false,
  keys = {
    { '<leader>pv', '<cmd>Oil<CR>', desc = 'Open file view' },
    {
      'gd',
      function()
        detail = not detail
        if detail then
          require('oil').set_columns({ 'icon', 'permissions', 'size', 'mtime' })
        else
          require('oil').set_columns({ 'icon' })
        end
      end,
      desc = 'Toggle file detail view',
    },
  },
}
