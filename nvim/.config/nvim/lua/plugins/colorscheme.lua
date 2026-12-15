return {
  'folke/tokyonight.nvim',
  lazy = false,
  priority = 1000,
  -- The cache ignores color changes that come without a new theme version
  opts = { cache = false },
  config = function(_, opts)
    require('tokyonight').setup(opts)
    vim.cmd.colorscheme('tokyonight-night')
  end,
}
