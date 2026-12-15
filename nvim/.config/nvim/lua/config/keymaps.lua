-- Allow moving highlighted content up or down
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")

-- Split window
vim.keymap.set('n', '<leader>ss', ':split<CR><C-w>w', { desc = '[S]plit horizontally' })
vim.keymap.set('n', '<leader>sv', ':vsplit<CR><C-w>w', { desc = '[S]plit [v]ertically' })

vim.keymap.set('n', '<leader>vd', vim.diagnostic.open_float, { desc = '[V]iew [d]iagnostic' })

-- Copy the current buffer's path relative to the Git repo's root: the file, or
-- the directory shown in an oil buffer (whose name is an `oil://` URL)
-- Essentially a smarter way of `:!ls %:p | pbcopy`
vim.keymap.set('n', '<leader>yp', function()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.filetype == 'oil' then
    path = require('oil').get_current_dir(0) or ''
  end

  local root = path ~= '' and vim.fs.root(path, '.git')
  local relative = root and vim.fs.relpath(root, path)
  if not relative then
    vim.notify('Current buffer is not in a Git repository', vim.log.levels.WARN)
    return
  end

  vim.fn.setreg('+', relative)
end, { desc = 'Copy repo-relative path' })

-- Builtin undo tree (`:help undotree`), loaded on first use
vim.keymap.set('n', '<leader>u', function()
  vim.cmd.packadd('nvim.undotree')
  require('undotree').open()
end, { desc = 'Toggle [U]ndotree' })

-- Navigate the quickfix's content more easily
vim.keymap.set('n', '<C-j>', '<cmd>cnext<CR>zz', { desc = 'Next quickfix item' })
vim.keymap.set('n', '<C-k>', '<cmd>cprev<CR>zz', { desc = 'Previous quickfix item' })

-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Don't yank with x
vim.keymap.set('n', 'x', '"_x')
