return {
  init_options = {
    provideFormatter = false,
  },
  settings = {
    json = {
      validate = { enable = true },
      -- Files with a $schema property don't need an entry here
      schemas = {
        {
          fileMatch = { 'package.json' },
          url = 'https://www.schemastore.org/package.json',
        },
        {
          fileMatch = { 'tsconfig*.json', 'jsconfig*.json' },
          url = 'https://www.schemastore.org/tsconfig.json',
        },
      },
    },
  },
}
