return {
  'ibhagwan/fzf-lua',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  opts = {
    grep = {
      -- Also search dotfiles (.github/, .eslintrc, stow package dirs)
      hidden = true,
      -- fzf-lua's default rg_opts plus these globs:
      --   !.git/: not gitignored, so `hidden` would search it
      --   !node_modules/: rg only honors .gitignore inside a git repo
      --   lockfiles: committed and huge, they flood the results
      rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g '!.git/' -g '!node_modules/' -g '!package-lock.json' -g '!pnpm-lock.yaml' -g '!yarn.lock' -e",
    },
    keymap = {
      fzf = {
        ['ctrl-q'] = 'select-all+accept',
      },
    },
    previewers = {
      builtin = {
        -- 50KiB
        syntax_limit_b = 1024 * 50,
      },
    },
    -- Use fzf-lua for vim.ui.select (code actions, `z=`, `:tselect`, ...)
    ui_select = {},
  },
  -- `keys` would otherwise make this lazy, and `ui_select` is only registered
  -- by setup(), which must run before the first vim.ui.select call.
  lazy = false,
  keys = {
    { '<leader><space>', '<cmd>FzfLua buffers<CR>', desc = '[ ] Find existing buffers' },
    { '<leader>/', '<cmd>FzfLua lgrep_curbuf<CR>', desc = '[/] Fuzzily search in current buffer' },
    { '<leader>sf', '<cmd>FzfLua git_files<CR>', desc = '[S]earch [F]iles' },
    { '<leader>sg', '<cmd>FzfLua grep_project<CR>', desc = '[S]earch by [G]rep' },
    { '<leader>sd', '<cmd>FzfLua diagnostics_workspace<CR>', desc = '[S]earch [D]iagnostics' },
    { '<leader>sw', '<cmd>FzfLua grep_cword<CR>', desc = '[S]earch current [W]ord' },
  },
}
