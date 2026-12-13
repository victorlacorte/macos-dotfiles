return {
  settings = {
    -- Without a css.lint table, the server fails to validate embedded CSS and JavaScript
    css = {
      lint = {
        -- The server doesn't know Tailwind's at-rules (@theme, @apply, ...)
        unknownAtRules = 'ignore',
      },
    },
  },
}
