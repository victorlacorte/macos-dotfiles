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
          -- Read the columns from oil instead of tracking them here: it refuses
          -- to change them while any oil buffer has unsaved edits
          local showing_detail = #require('oil.config').columns > 1
          require('oil').set_columns(showing_detail and { 'icon' } or { 'icon', 'permissions', 'size', 'mtime' })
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
