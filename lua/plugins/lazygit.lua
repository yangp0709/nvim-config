-- lazygit (<leader>gg, from LazyVim): less on screen so it's easier to read. Its colors already follow
-- Neovim's theme. Settings: https://github.com/jesseduffield/lazygit/blob/master/docs/Config.md
return {
  "folke/snacks.nvim",
  opts = {
    lazygit = {
      config = {
        gui = {
          showCommandLog = false, -- hide the "Command log" box (bottom right)
          showRandomTip = false,
          expandFocusedSidePanel = true, -- the box you're in grows and the others shrink
          expandedSidePanelWeight = 3,
          sidePanelWidth = 0.4, -- room for long branch names
        },
      },
    },
  },
}
