return {
  -- Adds git related signs to the gutter, as well as utilities for managing changes
  'lewis6991/gitsigns.nvim',
  opts = {
    on_attach = function(bufnr)
      local gitsigns = require('gitsigns')

      vim.keymap.set('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal({ ']c', bang = true })
        else
          gitsigns.nav_hunk('next')
        end
      end, { buf = bufnr, desc = 'Next hunk' })

      vim.keymap.set('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal({ '[c', bang = true })
        else
          gitsigns.nav_hunk('prev')
        end
      end, { buf = bufnr, desc = 'Prev hunk' })

      vim.keymap.set('n', '<leader>ph', gitsigns.preview_hunk, { buf = bufnr, desc = '[P]review [H]unk' })

      vim.keymap.set('n', '<leader>vh', function()
        gitsigns.setqflist('all')
      end, { buf = bufnr, desc = '[V]iew hunks' })

      -- On a file with merge or rebase conflicts, this opens a three-way view:
      -- ours (:2) | working file | theirs (:3)
      vim.keymap.set('n', '<leader>vc', gitsigns.diffthis, { buf = bufnr, desc = '[V]iew [c]hanges' })
    end,
  },
}
