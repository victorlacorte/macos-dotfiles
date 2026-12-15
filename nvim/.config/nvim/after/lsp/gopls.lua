return {
  filetypes = {
    'go',
    'gomod',
    'gosum',
    'gotmpl',
    'gowork',
  },
  settings = {
    gopls = {
      staticcheck = true,
      usePlaceholders = true,
      templateExtensions = { 'tmpl', 'gotmpl' },
    },
  },
}
