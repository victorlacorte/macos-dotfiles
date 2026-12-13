return {
  init_options = {
    -- conform formats CSS with oxfmt
    provideFormatter = false,
  },
  settings = {
    css = {
      lint = {
        -- cssls doesn't know Tailwind's at-rules (@theme, @apply, ...)
        unknownAtRules = 'ignore',
      },
    },
  },
}
