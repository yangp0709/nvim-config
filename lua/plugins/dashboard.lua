-- Home screen: a Hello! banner and a short menu on the left; Shanghai skyline art and your GitHub PRs on the right.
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
██╗  ██╗███████╗██╗     ██╗      ██████╗ ██╗
██║  ██║██╔════╝██║     ██║     ██╔═══██╗██║
███████║█████╗  ██║     ██║     ██║   ██║██║
██╔══██║██╔══╝  ██║     ██║     ██║   ██║╚═╝
██║  ██║███████╗███████╗███████╗╚██████╔╝██╗
╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝ ╚═════╝ ╚═╝]]

    -- stylua: ignore
    opts.dashboard.preset.keys = {
      -- See Changes: pick a branch and review what it changes vs main, same as <leader>gv (only inside a git repo)
      { icon = "󰦓 ", key = "c", desc = "See Changes", action = "<leader>gv", enabled = function() return Snacks.git.get_root() ~= nil end },
      { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
      { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
      { icon = " ", key = "r", desc = "Recent Repos", action = recent_repos },
      { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
      { icon = " ", key = "q", desc = "Quit", action = ":qa" },
    }

    -- The picture needs two columns side by side and about 31 rows. When a split (like Claude Code or a
    -- terminal) makes the window narrower or shorter, drop the tall picture and the spacer, so the menu
    -- and your PRs still fit. These are re-checked whenever the window is resized.
    local function room_for_picture(self)
      return self._size.width >= 2 * self.opts.width + self.opts.pane_gap and self._size.height >= 31
    end

    opts.dashboard.sections = {
      -- Left: logo, menu, startup time (the spacer lines it up with the taller right column)
      function(self)
        return room_for_picture(self) and { text = "", padding = 4 } or {}
      end,
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      { section = "startup" },

      -- Right: the picture, then your open PRs across GitHub
      function(self)
        return room_for_picture(self)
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
        -- GH_PAGER=cat: no pager, which would take a row for its ":" prompt and hide the last PR
        cmd = [[GH_PAGER=cat gh search prs --author=@me --state=open --limit 4 --json repository,number,title --jq 'if length == 0 then "No open PRs" else .[] | ("\(.repository.name)#\(.number) \(.title)" | if length > 54 then .[0:53] + "…" else . end) end']],
        height = 4,
        padding = 1,
        indent = 3,
        ttl = 5 * 60,
      },
    }
  end,
}
