return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    -- Parsers to install at startup (no-op if already present)
    -- https://github.com/nvim-treesitter/nvim-treesitter/blob/main/SUPPORTED_LANGUAGES.md
    local ensure_installed = {
      'bash',
      'json',
      'lua',
      'luadoc',
      'luap',
      'markdown',
      'markdown_inline',
      'sql',
      'terraform',
      'toml',
      'vim',
      'vimdoc',
      'xml',
      'yaml',

      'diff',
      'git_config',
      'git_rebase',
      'gitcommit',

      'astro',
      'html',
      'css',
      'javascript',
      'jsdoc',
      'styled',
      'typescript',
      'tsx',

      'elixir',
      'heex',
      'eex',

      'go',
      'gomod',
      'gosum',
      'gotmpl',
      'gowork',
      'make',
      'helm',
      'templ',

      'c_sharp',
      'python',
      'swift',

      'cpp',
      'csv',
      'dockerfile',
      'editorconfig',
      'gitignore',
      'racket',
      'regex',
      'zsh',
    }

    require('nvim-treesitter').install(ensure_installed)

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-setup', { clear = true }),
      callback = function(ev)
        local buf = ev.buf
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end

        -- start() turns off Vim's regex syntax, so without a highlights query
        -- the buffer would have no highlighting at all.
        if not vim.treesitter.query.get(lang, 'highlights') then
          return
        end

        vim.treesitter.start(buf, lang)

        -- Without an indents query, indentexpr() returns 0 for every line. Keep
        -- the runtime's indent script instead.
        if vim.treesitter.query.get(lang, 'indents') then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        vim.wo[0][0].foldmethod = 'expr'
        vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        vim.wo[0][0].foldlevel = 99
      end,
    })
  end,
}
