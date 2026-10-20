# Neovim config

[LazyVim](https://github.com/LazyVim/LazyVim) for macOS, with Claude Code, a custom home screen, and an IDE-style layout.

## Setting up a new Mac

1. **Install Homebrew** (skip if you have it). This also installs Apple's command-line tools, including `git`. Follow the "add Homebrew to your PATH" lines it prints at the end.

   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. **Clone this config.** If the Mac already has one, move it aside first with `mv ~/.config/nvim ~/.config/nvim.old`.

   ```bash
   git clone https://github.com/yangp0709/nvim-config ~/.config/nvim
   ```

3. **Install everything it uses** (Neovim, ripgrep, fd, tree-sitter-cli, lazygit, gh, herdr, Claude Code, and the Nerd Font) from the `Brewfile`:

   ```bash
   brew bundle --file ~/.config/nvim/Brewfile
   ```

4. **Open Neovim once.** It downloads every plugin, language tool, and syntax parser at the versions pinned in `lazy-lock.json`. Quit and reopen when it's done.

   ```bash
   nvim
   ```

5. **One-time settings:**
   - **Terminal font:** Terminal → Settings → Profiles → your profile → Text → Font → **JetBrainsMono Nerd Font Mono**. Without it, icons show as boxes.
   - **GitHub:** run `gh auth login` so the home screen can show your PRs.
   - **Claude Code:** run `claude` once and log in, so `<space>ac` works.

## What's added on top of LazyVim

| Where | What |
| --- | --- |
| `lua/plugins/dashboard.lua` | Home screen: Hello! banner, menu (**See Changes** reviews the branch), Shanghai art, your open PRs |
| `lua/plugins/review.lua` | `<space>gv` pick a branch and review its changes vs main (including uncommitted work in its worktree); `<space>gV` uncommitted changes split into Staged Changes / Changes like VS Code; paste a GitHub PR link into `<space>gv` to review someone else's PR; comment and copy notes for Claude |
| `lua/plugins/bufferline.lua` | Tab bar always shown, so windows don't shift a row (which garbled Claude's panel) |
| `lua/plugins/lazygit.lua` | lazygit (`<space>gg`) with less on screen: no command log or tips, and the box you're in grows |
| `lua/config/autocmds.lua` | File tree opens on the left when you open a file |
| `lua/config/options.lua` | Soft-wrap long lines |
| `lazyvim.json` | Enables LazyVim's Claude Code and Markdown extras (`<space>cp` previews Markdown in the browser) |
