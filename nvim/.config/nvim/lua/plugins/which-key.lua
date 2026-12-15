return { -- Useful plugin to show you pending keybinds.
  'folke/which-key.nvim',
  opts = {
    -- delay between pressing a key and opening which-key (milliseconds)
    -- this setting is independent of vim.opt.timeoutlen
    delay = 0,
    spec = {
      { '<leader>g', group = 'Go to / Git' },
      { '<leader>p', group = 'Project / preview' },
      { '<leader>s', group = 'Search / split' },
      { '<leader>v', group = 'View' },
    },
  },
}
