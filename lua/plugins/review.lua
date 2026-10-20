-- Review changes (yours or Claude's) like GitHub's "Files changed" tab, then hand comments back to Claude.
-- https://github.com/georgeguimaraes/review.nvim, with diffs by https://github.com/esmuellert/codediff.nvim
--
-- <leader>gv, or c on the home screen: pick one of your branches and see everything it changes vs main.
-- Your current branch, and any branch open in another worktree (like a herdr space), include uncommitted
-- edits and new files; other branches show what's committed. Nothing gets checked out. A branch with no
-- commits of its own yet opens like VS Code's Source Control instead, split into Staged Changes and Changes.
-- <leader>gV: that VS Code-style view of the uncommitted changes here. In it, - stages or unstages a file.
-- Someone else's PR: paste its GitHub link (or type #123) into <leader>gv's search box and press Enter.
-- Inside the review (side by side): <tab>/<s-tab> next/previous file, ]c/[c next/previous change,
-- t one-pane view with long lines wrapped, i comment on a line, C copy all comments (paste them into
-- Claude), q close, ? all keys.
-- To commit or push from there, open lazygit with <leader>gg.

-- Branch picker preview: only what's on the branch since it left main (its commits, then the files it
-- changes). For your current branch or one open in another worktree ($3), the files include uncommitted
-- edits and new files.
local branch_summary = [[
[ -n "$3" ] && cd "$3"
base=$(git merge-base origin/HEAD "$1") || exit 1
printf '\033[1mCommits on this branch\033[0m\n'
git log --color=always --format='  %C(yellow)%h%C(reset) %s %C(dim)(%cr)%C(reset)' "$base..$1" | grep . || echo "  none"
printf '\n\033[1mFiles changed vs main\033[0m\n'
if [ "$2" = current ]; then
  git diff --color=always --stat "$base" | grep . || echo "  none"
  git ls-files --others --exclude-standard | sed 's/^/ (new file) /'
else
  git diff --color=always --stat "$base" "$1" | grep . || echo "  none"
fi
]]

-- Branches checked out in other worktrees (like herdr spaces), mapped to their folders
local function other_worktrees()
  local here = vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]
  local folders, folder = {}, nil
  for _, line in ipairs(vim.fn.systemlist({ "git", "worktree", "list", "--porcelain" })) do
    folder = line:match("^worktree (.+)") or folder
    local branch = line:match("^branch refs/heads/(.+)")
    if branch and folder ~= here then
      folders[branch] = folder
    end
  end
  return folders
end

-- A review opens every file it shows, and they stayed open (as tabs at the top) after closing it with q.
-- Note which files were open before a review starts; when it closes, close the ones it opened, unless you
-- changed them or they're showing in another window. Switching to another review keeps the first list.
local open_before = {} -- review tab -> files open before it started
local next_open_before -- for the review about to open
local function remember_open_files()
  if next_open_before then
    return
  end
  local files = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    files[buf] = vim.bo[buf].buflisted or nil
  end
  next_open_before = files
  vim.defer_fn(function() -- the review never opened (say, a merged PR with nothing to show)
    if next_open_before == files then
      next_open_before = nil
    end
  end, 60000)
end
local function close_review_files(before)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local opened = vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
    if opened and not before[buf] and not vim.bo[buf].modified and #vim.fn.win_findbuf(buf) == 0 then
      pcall(vim.api.nvim_buf_delete, buf, {})
    end
  end
end

-- Close the review open in this tab, if any (like q does), so a new one replaces it instead of piling up as tabs
local function close_review()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "codediff-explorer" then
      next_open_before = open_before[vim.api.nvim_get_current_tabpage()]
      return require("review").close()
    end
  end
end

-- A pasted GitHub PR link (or #123): review it with codediff, which fetches the PR without checking it out.
-- Returns false when the text isn't a PR.
local function review_pr(typed)
  local repo, number = typed:match("github%.com/([^/]+/[^/]+)/pull/(%d+)")
  number = number or typed:match("^%s*#(%d+)%s*$")
  if not number then
    return false
  end
  local origin = vim.fn.systemlist({ "git", "remote", "get-url", "origin" })[1] or ""
  if repo and not origin:lower():find(repo:lower(), 1, true) then
    vim.notify("That PR is in " .. repo .. ". Open Neovim in that repo to review it.", vim.log.levels.WARN)
    return true
  end
  close_review()
  remember_open_files()
  vim.api.nvim_create_autocmd("User", {
    pattern = "CodeDiffOpen",
    once = true,
    callback = vim.schedule_wrap(function()
      require("review")._check_codediff_session() -- review.nvim's keys (i comment, <tab>, r, C) in the PR review too
    end),
  })
  vim.cmd.CodeDiff({ "pr", number })
  return true
end

return {
  {
    "georgeguimaraes/review.nvim",
    version = "*",
    dependencies = { "esmuellert/codediff.nvim", "MunifTanjim/nui.nvim" },
    cmd = "Review",
    keys = {
      {
        "<leader>gv",
        function()
          -- LazyVim's branch picker instead of review.nvim's, which also lists every branch on GitHub:
          -- just your local branches, most recently changed first, by name only (the summary is on the right).
          -- Enter reviews the branch instead of switching to it.
          local worktrees = other_worktrees()
          Snacks.picker.git_branches({
            title = "Review Branch (or paste a PR link)",
            args = { "-c", "branch.sort=-committerdate" },
            format = function(item)
              return {
                { item.current and " " or "  ", "SnacksPickerGitBranchCurrent" },
                { item.branch or "(detached HEAD)", "SnacksPickerGitBranch" },
              }
            end,
            preview = function(ctx)
              local branch = ctx.item.branch
              if branch then
                local live = (ctx.item.current or worktrees[branch]) and "current" or ""
                local cmd = { "sh", "-c", branch_summary, "sh", branch, live, worktrees[branch] or "" }
                require("snacks.picker.preview").cmd(cmd, ctx)
              end
            end,
            confirm = function(picker, item)
              local typed = picker.input:get()
              picker:close()
              if typed:find("/pull/%d") or not (item and item.branch) then
                return review_pr(typed)
              end
              close_review()
              remember_open_files()
              -- A branch open in another worktree: review that worktree's files, uncommitted work included.
              -- codediff finds the repo from the current file, else the folder, so start the review from a
              -- throwaway tab set to that folder (the review tab inherits it), then close the throwaway tab.
              local folder = worktrees[item.branch]
              if folder then
                vim.cmd.tabnew()
                vim.bo.bufhidden = "wipe"
                vim.cmd.tcd(vim.fn.fnameescape(folder))
                local throwaway = vim.api.nvim_get_current_tabpage()
                vim.api.nvim_create_autocmd("User", {
                  pattern = "CodeDiffOpen",
                  once = true,
                  callback = vim.schedule_wrap(function()
                    if vim.api.nvim_tabpage_is_valid(throwaway) then
                      vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(throwaway))
                    end
                  end),
                })
              end
              -- No commits of its own yet, so all its work is uncommitted: show it split into Staged Changes and
              -- Changes (the same files a comparison with main would show)
              local own = vim.fn.systemlist({ "git", "rev-list", "--count", "origin/HEAD.." .. item.branch })[1]
              if (item.current or folder) and own == "0" then
                vim.cmd.Review()
              else
                vim.cmd.Review({ "branch", item.branch })
              end
            end,
          })
        end,
        desc = "Review Branch Changes vs Main",
      },
      {
        "<leader>gV",
        function()
          close_review()
          remember_open_files()
          vim.cmd.Review()
        end,
        desc = "Review Uncommitted (Staged Changes / Changes)",
      },
    },
    opts = {},
  },
  {
    "esmuellert/codediff.nvim",
    opts = { explorer = { width = 20 } }, -- the Changes list (default 40 columns)
    config = function(_, opts)
      require("codediff").setup(opts)

      -- Pasted PR links: codediff first runs `git ls-remote`, which makes GitHub send every ref in the repo
      -- (every PR ever opened) and took 11 s in a big monorepo. Read the main branch name from the local repo
      -- instead, and check just this PR's refs with dry-run fetches (about a second), stopping at the first
      -- one found. Falls back to codediff's own lookup when the repo doesn't know its main branch.
      local git = require("codediff.core.git")
      local list_remote_refs = git.list_remote_refs
      function git.list_remote_refs(remote, refs, git_root, callback)
        if vim.in_fast_event() then
          return vim.schedule(function()
            git.list_remote_refs(remote, refs, git_root, callback)
          end)
        end
        local head =
          vim.fn.systemlist({ "git", "-C", git_root, "symbolic-ref", "refs/remotes/" .. remote .. "/HEAD" })[1]
        if vim.v.shell_error ~= 0 or not head then
          return list_remote_refs(remote, refs, git_root, callback)
        end
        callback = vim.schedule_wrap(callback)
        local found =
          { refs = {}, default_branch = (head:gsub("^refs/remotes/" .. vim.pesc(remote) .. "/", "refs/heads/")) }
        -- codediff uses the first merge ref it finds, else the first head ref, so check in that order
        local order = vim.tbl_filter(function(ref)
          return ref:match("/merge$") ~= nil
        end, refs)
        vim.list_extend(
          order,
          vim.tbl_filter(function(ref)
            return ref:match("/merge$") == nil
          end, refs)
        )
        local function check(i)
          local ref = order[i]
          if not ref then
            return callback(nil, found)
          end
          vim.system({ "git", "fetch", "--dry-run", "--no-tags", remote, ref }, { cwd = git_root }, function(result)
            if result.code == 0 then
              found.refs[ref] = "found"
              if ref:match("/merge$") or ref:match("/head$") then
                return callback(nil, found)
              end
            end
            check(i + 1)
          end)
        end
        check(1)
      end

      -- codediff sizes its panes as if the tab held nothing else, so switching views with t (or showing a
      -- new file alone) squeezed a panel like Claude's, and the file list, down to a few columns. Keep every
      -- window that isn't a code pane at the width it had, and split what's left evenly between the sides.
      local lifecycle = require("codediff.ui.lifecycle")
      local function side_widths(tabpage)
        local review = lifecycle.get_session(tabpage)
        local widths = {}
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tabpage)) do
          local code = win == review.original_win or win == review.modified_win or win == review.result_win
          if not code and vim.api.nvim_win_get_config(win).relative == "" then
            widths[win] = vim.api.nvim_win_get_width(win)
          end
        end
        return widths
      end
      local function restore(tabpage, widths)
        for win, width in pairs(widths) do
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_set_width(win, width)
          end
        end
        local review = lifecycle.get_session(tabpage)
        local left, right = review and review.original_win, review and review.modified_win
        if
          review
          and review.layout ~= "inline"
          and left
          and right
          and left ~= right
          and vim.api.nvim_win_is_valid(left)
          and vim.api.nvim_win_is_valid(right)
        then
          vim.api.nvim_win_set_width(
            left,
            math.floor((vim.api.nvim_win_get_width(left) + vim.api.nvim_win_get_width(right)) / 2)
          )
        end
      end

      local before_switch = {} -- widths from just before t, kept while the switch finishes
      local layout = require("codediff.ui.layout")
      local arrange = layout.arrange
      local config = require("codediff.config")
      function layout.arrange(tabpage)
        local review = lifecycle.get_session(tabpage)
        if not review then
          return arrange(tabpage)
        end
        local widths = before_switch[tabpage] or side_widths(tabpage)
        -- One code pane (the one-pane view, or a new or deleted file): codediff sizes it to the whole screen
        -- minus the file list, which squeezes Claude's panel to a few columns for a moment, long enough for
        -- Claude to redraw itself tiny. Skip that: keep the file list and other panels at their widths, and
        -- the code pane takes what's left.
        local panel = review.panel and review.panel.view
        local panel_config = config.options[review.panel and review.panel.name or "explorer"] or {}
        local panel_width = panel_config.position ~= "bottom" and panel_config.width
        local left_ok = review.original_win and vim.api.nvim_win_is_valid(review.original_win)
        local right_ok = review.modified_win and vim.api.nvim_win_is_valid(review.modified_win)
        local one_pane = review.single_pane
          or review.layout == "inline"
          or review.original_win == review.modified_win
          or left_ok ~= right_ok
        local panel_on_left = panel and panel.winid and vim.api.nvim_win_is_valid(panel.winid) and not panel.is_hidden
        if one_pane and panel_on_left and panel_width and vim.tbl_count(widths) > 1 then
          vim.api.nvim_win_set_width(panel.winid, panel_width)
        else
          arrange(tabpage)
        end
        restore(tabpage, widths)
      end

      -- t closes a pane, or adds one a moment later, so note the widths before it starts and keep using them
      -- for the layout passes that follow
      local toggle = require("codediff.ui.view.toggle")
      local switch = toggle.toggle
      function toggle.toggle(tabpage)
        tabpage = tabpage or vim.api.nvim_get_current_tabpage()
        if not lifecycle.get_session(tabpage) then
          return switch(tabpage)
        end
        local widths = before_switch[tabpage] or side_widths(tabpage)
        before_switch[tabpage] = widths
        vim.defer_fn(function()
          if before_switch[tabpage] == widths then
            before_switch[tabpage] = nil
          end
        end, 2000)
        local ok, result = pcall(switch, tabpage)
        restore(tabpage, widths)
        assert(ok, result)
        return result
      end
    end,
    init = function()
      -- codediff turns wrapping off whenever it shows a file and has no setting for it yet
      -- (https://github.com/esmuellert/codediff.nvim/issues/50), so switch it back on right after, in the
      -- one-pane view. The side-by-side view stays unwrapped, since wrapping would put its panes out of line.
      -- codediff says which window is its code pane, so other windows (like Claude's panel) don't matter.
      local function wrap_pane()
        local lifecycle = package.loaded["codediff.ui.lifecycle"] -- loaded once a review has been opened
        local review = lifecycle and lifecycle.get_session(vim.api.nvim_get_current_tabpage())
        local win = review and review.layout == "inline" and review.modified_win
        if win and vim.api.nvim_win_is_valid(win) and not vim.wo[win].wrap then
          vim.wo[win].wrap = true
        end
      end
      local function wrap_soon()
        vim.schedule(wrap_pane)
      end
      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeDiffOpen",
        callback = function(ev)
          open_before[ev.data.tabpage], next_open_before = next_open_before, nil
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeDiffClose",
        callback = function(ev)
          local before = open_before[ev.data.tabpage]
          open_before[ev.data.tabpage] = nil
          if before then
            vim.defer_fn(function() -- once the review tab is gone
              close_review_files(before)
            end, 100)
          end
        end,
      })
      -- the moments codediff turns it off
      vim.api.nvim_create_autocmd("OptionSet", { pattern = "wrap", callback = wrap_soon })
      vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter", "WinEnter", "FileType" }, { callback = wrap_soon })
    end,
  },
}
