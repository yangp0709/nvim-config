-- Claude Code panel (from LazyVim's ai.claudecode extra): open at 40% of the screen width instead of 30%
return {
  "coder/claudecode.nvim",
  opts = {
    terminal = {
      split_width_percentage = 0.4,
    },
  },
}
