-- Tab bar at the top (from LazyVim): always show it. LazyVim hides it when only one file is open, which
-- moved every window by a row. Claude's panel then got a resize and redrew itself garbled, e.g. on ]f in a
-- review, going between a new file (one pane) and an edited file (two panes).
-- Its empty part matches the background, so with no files open (the home screen) it isn't a dark bar.
return {
  "akinsho/bufferline.nvim",
  opts = {
    options = { always_show_bufferline = true },
    highlights = { fill = { bg = { attribute = "bg", highlight = "Normal" } } },
  },
}
