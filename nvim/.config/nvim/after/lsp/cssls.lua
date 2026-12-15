-- cssls doesn't know Tailwind's at-rules (@theme, @apply, ...)
local lint = { unknownAtRules = 'ignore' }

return {
  init_options = {
    -- conform formats CSS, Less and SCSS with oxfmt
    provideFormatter = false,
  },
  -- The server reads each language's settings separately
  settings = {
    css = { lint = lint },
    less = { lint = lint },
    scss = { lint = lint },
  },
}
