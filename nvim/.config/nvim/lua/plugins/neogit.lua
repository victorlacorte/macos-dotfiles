return {
  'NeogitOrg/neogit',
  dependencies = {
    'sindrets/diffview.nvim',
  },
  cmd = 'Neogit',
  keys = {
    { '<leader>gs', '<cmd>Neogit<cr>', desc = 'Neo[g]it [s]how' },
  },
}
