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
| `lua/plugins/dashboard.lua` | Home screen: logo, menu, Shanghai art, your open PRs |
| `lua/plugins/claudecode.lua` | Claude Code panel (`<space>ac`) opens at 40% width |
| `lua/plugins/markdown.lua` | Turns off markdownlint's style warnings in Markdown files |
| `lua/plugins/diffview.lua` | `<space>gv` branch changes vs main, `<space>gV` file history |
| `lua/config/autocmds.lua` | File tree opens on the left when you open a file |
| `lua/config/options.lua` | Soft-wrap long lines |
| `lazyvim.json` | Enables LazyVim's Claude Code and Markdown extras (`<space>cp` previews Markdown in the browser) |
