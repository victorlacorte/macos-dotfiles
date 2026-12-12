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
  init = function()
    local fzf = require('fzf-lua')

    vim.keymap.set('n', '<leader><space>', fzf.buffers, { desc = '[ ] Find existing buffers' })
    vim.keymap.set('n', '<leader>/', fzf.lgrep_curbuf, { desc = '[/] Fuzzily search in current buffer' })
    vim.keymap.set('n', '<leader>sf', fzf.git_files, { desc = '[S]earch [F]iles' })
    vim.keymap.set('n', '<leader>sg', fzf.grep_project, { desc = '[S]earch by [G]rep' })
    vim.keymap.set('n', '<leader>sd', fzf.diagnostics_workspace, { desc = '[S]earch [D]iagnostics' })
    vim.keymap.set('n', '<leader>sw', fzf.grep_cword, { desc = '[S]earch current [W]ord' })
  end,
}
