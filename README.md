# nvim

Neovim 0.12 config: lazy.nvim, telescope, harpoon, fugitive, undotree, nvim-cmp, Copilot, Mason LSP,
Claude Code + Codex in tmux panes.

## Setup (macOS)

```sh
brew install neovim tmux ripgrep tree-sitter-cli node go
brew install --cask temurin@21 codex    # Java LSP needs JDK 21+, Codex CLI
curl -fsSL https://claude.ai/install.sh | bash   # Claude Code
git clone https://github.com/mircomesserschmidt/nvim ~/.config/nvim
ln -sf ~/.config/nvim/tmux.conf ~/.tmux.conf
```

Start `tmux`, then `nvim`. Plugins, parsers and language servers install on the first start
(`:Lazy`, `:Mason` show progress).

## Languages

Mason installs: lua_ls, rust_analyzer, clangd, jdtls, ts_ls, gopls, pylsp.
Built-in LSP keys (Neovim 0.11+): `K` hover, `grn` rename, `gra` code action, `grr` references,
`gri` implementation, `gO` symbols, `[d` `]d` diagnostics. Added: `gd` definition, `<leader>f` format.

## Keymaps (leader = Space)

| Key | Action |
|---|---|
| `<leader>pv` | file explorer (netrw) |
| `<leader>pf` · `<leader>gf` · `<leader>ps` | find files · git files · grep |
| `<leader>a` · `<C-h>` | harpoon: add file · menu |
| `<C-j>` `<C-k>` `<C-l>` `<C-n>` | harpoon: file 1 · 2 · 3 · 4 |
| `<leader>gs` · `<leader>u` · `<leader>cs` | git (fugitive) · undotree · clear search |
| insert `<C-j>` · `<C-k>` · `<C-l>` | Copilot: accept word · accept all · next suggestion |
| insert `<C-n>` `<C-p>` · `<Tab>` | completion: next · previous · confirm |
| `<leader>cc` | Claude: open / hide / show pane |
| visual `<leader>cs` | Claude: send selection |
| `<leader>cy` · `<leader>cn` | Claude: accept · reject proposed change (or `:w` · `:q`) |
| `<leader>xx` | Codex: open / hide / show pane |
| `<leader>xs` | Codex: type current file (visual: `file:10-20`) into its prompt |
| tmux `prefix h/j/k/l` · `prefix ;` | move between Neovim and the AI panes · last pane |
