return {
  settings = {
    css = {
      lint = {
        -- cssls doesn't know Tailwind's at-rules (@theme, @apply, ...)
        unknownAtRules = 'ignore',
      },
    },
  },
}
