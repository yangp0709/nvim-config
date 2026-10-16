-- Markdown (from LazyVim's lang.markdown extra): keep the preview and rendering, but turn off
-- markdownlint's style warnings (trailing spaces, blank lines, first-line heading, ...)
return {
  "mfussenegger/nvim-lint",
  opts = { linters_by_ft = { markdown = {} } },
}
