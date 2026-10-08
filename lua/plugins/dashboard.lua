-- Home screen: NVIM logo and a short menu on the left; Shanghai skyline art and your GitHub PRs on the right.
-- Layout based on the `github` example from snacks.nvim:
-- https://github.com/folke/snacks.nvim/blob/main/docs/dashboard.md#github
--
-- dashboard/shanghai.ans is grayscale braille art (2x4 dots per character) made from a pikbest.com
-- illustration; pikbest's license applies if this config is shared publicly.

local art = vim.fn.stdpath("config") .. "/dashboard/shanghai.ans"

-- Repos you've opened recently, plus git repos directly inside your home folder
local function recent_repos()
  local hidden_in_home = "^" .. vim.pesc(vim.fs.normalize("~")) .. "/%.[^/]+$" -- e.g. ~/.nvm
  Snacks.picker.projects({
    dev = { "~" },
    patterns = { ".git" },
    transform = function(item)
      return not item.file:match(hidden_in_home)
    end,
  })
end

return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    opts.dashboard.preset.header = [[
███╗   ██╗██╗   ██╗██╗███╗   ███╗
████╗  ██║██║   ██║██║████╗ ████║
██╔██╗ ██║██║   ██║██║██╔████╔██║
██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]]

    -- stylua: ignore
    opts.dashboard.preset.keys = {
      { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
      { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
      { icon = " ", key = "r", desc = "Recent Repos", action = recent_repos },
      { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
      { icon = " ", key = "q", desc = "Quit", action = ":qa" },
    }

    -- Two columns need room for both panes side by side. When a split (like Claude Code) makes the
    -- window narrower, snacks stacks everything in one column, so drop the tall picture and the spacer.
    -- These are re-checked whenever the window is resized.
    local function wide(self)
      return self._size.width >= 2 * self.opts.width + self.opts.pane_gap
    end

    opts.dashboard.sections = {
      -- Left: logo, menu, startup time (the spacer lines it up with the taller right column)
      function(self)
        return wide(self) and { text = "", padding = 5 } or {}
      end,
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      { section = "startup" },

      -- Right: the picture, then your open PRs across GitHub
      function(self)
        return wide(self)
            and vim.uv.fs_stat(art)
            and {
              pane = 2,
              section = "terminal",
              cmd = "cat " .. vim.fn.shellescape(art) .. "; sleep .1",
              height = 24,
              padding = 1,
            }
          or {}
      end,
      {
        pane = 2,
        section = "terminal",
        title = "My Open PRs",
        icon = " ",
        key = "P", -- opens the full list on GitHub
        action = function()
          vim.ui.open("https://github.com/pulls")
        end,
        cmd = [[gh search prs --author=@me --state=open --limit 4 --json repository,number,title --jq 'if length == 0 then "No open PRs" else .[] | ("\(.repository.name)#\(.number) \(.title)" | .[0:54]) end']],
        height = 4,
        padding = 1,
        indent = 3,
        ttl = 5 * 60,
      },
    }
  end,
}
