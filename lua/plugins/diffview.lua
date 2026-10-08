-- Side-by-side diffs for reviewing a branch or PR, like GitHub's "Files changed" tab.
-- https://github.com/sindrets/diffview.nvim
--
-- Your own PR: just press <leader>gv on the branch.
-- Someone else's PR: <leader>gp, pick the PR, choose "Checkout", then <leader>gv.
-- Inside the view: <tab>/<s-tab> next/previous file, ]c/[c next/previous change, g? for all keys.
return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  opts = {},
  keys = {
    {
      "<leader>gv",
      function()
        if require("diffview.lib").get_current_view() then
          vim.cmd("DiffviewClose")
        else
          -- Everything since this branch left the default branch, plus uncommitted edits.
          -- The right side shows your actual files, so you can edit them in place.
          vim.cmd("DiffviewOpen origin/HEAD...HEAD --imply-local")
        end
      end,
      desc = "Branch Changes vs Main (Diffview)",
    },
    { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (Diffview)" },
  },
}
