# nvim

Neovim 0.12 config: lazy.nvim, telescope, harpoon, fugitive, gitsigns, undotree, nvim-cmp, Mason LSP,
Claude Code + Codex in a panel inside Neovim, with keep/revert for every change they make.

## Setup (macOS)

```sh
brew install neovim ripgrep tree-sitter-cli node go   # go: only for the Go LSP (gopls)
brew install --cask temurin@21 codex    # Java LSP needs JDK 21+, Codex CLI
curl -fsSL https://claude.ai/install.sh | bash   # Claude Code
git clone https://github.com/mircomesserschmidt/nvim ~/.config/nvim
ln -sf ~/.config/nvim/tmux.conf ~/.tmux.conf      # optional, if you use tmux
```

Start `nvim`. Plugins, parsers and language servers install on the first start
(`:Lazy`, `:Mason` show progress).

## Languages

Mason installs: lua_ls, rust_analyzer, clangd, jdtls, ts_ls, pylsp, and gopls once `go` is installed.
Built-in LSP keys (Neovim 0.11+): `K` hover, `grn` rename, `gra` code action, `grr` references,
`gri` implementation, `gO` symbols, `[d` `]d` diagnostics. Added: `gd` definition, `<leader>f` format.

C (`after/ftplugin/c.lua`, uses Apple clang from `xcode-select --install`): `<leader>rr` compile & run
in a terminal split, `<leader>rb` compile only (errors → quickfix, `]q` `[q`), `<leader>rd` compile & debug in lldb.

Rust (`after/ftplugin/rust.lua`, cargo inside a project, else rustc on the single file): same keys
`<leader>rr` run, `<leader>rb` build → quickfix, `<leader>rd` debug in rust-lldb, plus `<leader>rt` test, `<leader>rc` clippy.

## Keymaps (leader = Space)

| Key | Action |
|---|---|
| `<leader>pv` | file explorer (netrw) |
| `<leader>pf` · `<leader>gf` · `<leader>ps` | find files · git files · grep |
| `<leader>a` · `<C-h>` | harpoon: add file · menu |
| `<C-j>` `<C-k>` `<C-l>` `<C-n>` | harpoon: file 1 · 2 · 3 · 4 |
| `<leader>gs` · `<leader>u` · `<leader>cs` | git (fugitive) · undotree · clear search |
| insert `<C-n>` `<C-p>` · `<Tab>` | completion: next · previous · confirm |

## Claude Code & Codex

Both run in a panel on the right; type your prompt there and watch the file change on the left.
Claude shows each edit as a diff first (accept / reject). Codex writes files directly; Neovim
reloads them and gitsigns marks every changed line so you can keep or revert it.

| Key | Action |
|---|---|
| `<leader>cc` · `<leader>xx` | Claude · Codex: open / hide / show panel |
| visual `<leader>cs` · `<leader>cb` | Claude: send selection · add current file |
| `<leader>cy` · `<leader>cn` | Claude: accept · reject proposed change (or `:w` · `:q`) |
| `<leader>cm` | Claude: choose model |
| `<leader>xs` | Codex: type current file (visual: `file:10-20`) into its prompt |
| panel `<C-h>` · code `<C-w>l` | leave the panel · go back to it (`<C-\><C-n>` to scroll) |

## Keep / revert changes

Git's staging area is the checkpoint: staged = kept, unstaged = still to review.
Press `<leader>hA` before prompting, then step through what the AI changed.

| Key | Action |
|---|---|
| `]h` · `[h` | next · previous change |
| `<leader>hp` · `<leader>hd` | preview change · diff file against last checkpoint |
| `<leader>hk` · `<leader>hr` | keep · revert change (visual: selected lines; `hk` again = undo keep) |
| `<leader>hK` · `<leader>hR` | keep · revert all changes in file |
| `<leader>hl` | list all unreviewed changes (quickfix) |
| `<leader>hA` · `<leader>hX` | keep everything (new checkpoint) · revert everything to last checkpoint |
