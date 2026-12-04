# neovim

An opinionated AI-first Nix Neovim config built for Elixir, Ruby, TypeScript, Python and Rust, with GitHub Copilot and Claude Code. It should be easy to use,
have a vim aesthetic, and be fast. It should also be a reasonable replacement for a well-configured VS Code / Cursor setup.

## AI Setup

Inline suggestions come from GitHub Copilot through Neovim 0.12's built-in inline completion. Sign in once:

```vim
:LspCopilotSignIn
```

- `<Tab>` — accept the suggestion (types a normal Tab when there is none)
- `<M-]>` / `<M-[>` — next/previous suggestion
- `<Leader>uc` — toggle suggestions

Claude Code runs through [claudecode.nvim](https://github.com/coder/claudecode.nvim) and needs the `claude` CLI on your `PATH`.

## Clipboard Behavior

⚠️ **Important**: This configuration uses vim's local registers by default instead of the system clipboard. This may differ from other Neovim setups:

### Default Operations (Local Vim Clipboard)

- `y`, `Y` — Yank to vim register (not system clipboard)
- `p`, `P` — Paste from vim register
- `d`, `x`, `c`, `s` — Delete/change operations store content in vim register

### Global System Clipboard

- `Shift+Cmd+V` / `Shift+Ctrl+V` — Paste from global system clipboard
- `Ctrl+Shift+C` / `Cmd+Shift+C` — Copy to global system clipboard

This design keeps your vim operations local while providing explicit shortcuts for system clipboard integration when needed.

## Quick Try

Run the configuration without adding it to your setup:

```bash
nix run github:anshul/neovim
```

From a local checkout you can instead execute:

```bash
nix run
```

## Installation

### With home-manager

Add this flake to your inputs and then add the package to your configuration:

```nix
{
    inputs.neovim = {
      url = "github:anshul/neovim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
}
```

And then install it by adding `inputs.neovim.packages.${system}.default` to your packages

## Obsidian Integration

This configuration includes Obsidian.nvim for note-taking with the following features:

- **Auto-creates** `~/Documents/Obsidian` directory on first use
- **Wiki-style links** and note templates
- **Daily notes** with automatic date formatting
- **Quick navigation** between notes with fuzzy finding
- **Backlinks** and link management
- **Image attachments** support

The Obsidian vault will be automatically created at `~/Documents/Obsidian` when you first use any Obsidian command.

## How it is built

- [nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules) wraps Neovim. `module.nix` lists plugins and tools; the Lua config is plain Lua
  under `lua/nvim/`.
- Everything a normal session uses loads at startup. Heavy, occasional tools (DAP, Neogit, Octo, Obsidian, Iron, GrugFar, Claude Code, …) load on their key or
  command through [lze](https://github.com/BirdeeHub/lze).
- Language servers, formatters and linters come from Nix. Compilers and language runtimes (Elixir/Erlang, Ruby, Rust, Go, Node) come from each project's dev
  shell; Nix tools are appended to `PATH`, so project versions win. `ruby-lsp` and `gopls` start only when the project provides `ruby-lsp` / `go`.
- `nix flake check` builds the editor and runs `tests/smoke.lua`, which opens a file per language and checks highlighting, keymaps and every lazy plugin.

## Languages

| Language | Language server                    | Format / lint                                  |
| -------- | ---------------------------------- | ---------------------------------------------- |
| Elixir   | Expert                             | `mix format` (incl. HEEx), Credo               |
| Ruby     | ruby-lsp (from the project bundle) | RuboCop via ruby-lsp                           |
| TS / JS  | vtsls + ESLint                     | Biome when `biome.json` exists, else prettierd |
| Python   | basedpyright + Ruff                | Ruff                                           |
| Rust     | rust-analyzer via rustaceanvim     | rustfmt, Clippy                                |

## Keyboard Shortcuts

### General

- `<Leader>wv` / `<Leader>ws` — vertical/horizontal split
- `<C-h>` `<C-j>` `<C-k>` `<C-l>` — window navigation
- `<Leader>uw` `<Leader>us` — toggle wrap and spell
- `[t` `]t` — previous/next tab
- `<C-Up>` `<C-Down>` `<C-Left>` `<C-Right>` — resize windows
- `<Leader>w=` — equalize window sizes
- `[b` `]b` or `<A-Left>` `<A-Right>` or `<Cmd-Left>` `<Cmd-Right>` — previous/next buffer
- `<C-t>` — new tab
- `<C-n>` — open notes
- `<C-o>` — file finder
- `<C-p>` — git finder
- `<C-b>` — buffer finder
- `<C-d>` or `<Cmd-d>` — close buffer
- `<C-x>` — diagnostics list
- `<C-s>` — save file
- `<Tab>` — accept Copilot suggestion
- `<C-f>` — live grep
- `<Leader>qb` `<Leader>qB` `<Leader>qw` `<Leader>qt` `<Leader>qa` — close buffers/windows/tabs
- `<` / `>` in visual mode — keep selection while indenting
- `Q` — run macro in register `q`

### Pickers (fzf-lua)

- `<leader>ff` / `<leader>fg` / `<leader>fb` / `<leader>fp` / `<leader>fj` / `<leader>fm` — find files, git files, buffers, projects, jumps, marks
- `<leader>sg` / `<leader>sf` / `<leader>sb` / `<leader>st` — text search
- `<leader>tc` / `<leader>tr` / `<leader>tu` / `<leader>th` / `<leader>tH` / `<leader>tk` — command history, registers, undo tree, help, highlights, keymaps
- `<leader>ld` / `<leader>ls` — diagnostics and symbols
- `<leader>rr` — rename file
- `<leader>ns` — toggle scratch buffer
- `<leader>T` — toggle terminal

### LSP & Tools

- `gD` `gt` `gi` — LSP declaration/type/implementation
- `<leader>le` `<leader>la` `<leader>lp` `<leader>lf` `<leader>li` `[d` `]d` `<leader>ll` `<leader>lo` `<leader>lI` `<leader>lO` `gd` — diagnostics and
  navigation
- `<Leader>lr` — incremental rename
- `<Leader>lg` — generate docs
- `<Leader>lh` — show highlight group

### AI/Claude

- `<leader>cc` — toggle Claude Code
- `<leader>cc` (visual mode) — send selection to Claude
- `<leader>ci` — add current file to Claude
- `<leader>ca` / `<leader>cx` — accept / reject Claude's diff

### Debugging (DAP)

- `<leader>db` `<leader>dc` `<leader>do` — toggle breakpoint, continue, toggle UI

### Session Management

- `<leader>pl` `<leader>ps` `<leader>pr` `<leader>pq` `<leader>pd` `<leader>pp` — Possession session commands

### File Explorer & Files

- `-` — open Oil file explorer
- `<leader>/` — open Oil at the current file's directory
- Inside Oil: `<C-x>` split, `<C-v>` vsplit

### Git

- `]h` `[h` — next/previous hunk
- `<leader>hp` `<leader>hP` `<leader>hs` `<leader>hu` `<leader>hr` — hunk actions
- `<leader>ga` `<leader>gr` — stage/reset buffer
- `<leader>gg` `<leader>gc` — Neogit
- `<leader>gd` — open CodeDiff
- `<leader>gb` — blame line
- `<leader>gl` — LazyGit
- `<leader>go` — open in browser

### Grapple Marks

- `<leader>mm` `<leader>md` `<leader>ml` — tag, remove, list grapple marks
- `[g` `]g` — cycle marks
- `<leader>m1`..`<leader>m4` — select tagged file

### Indentation & Folding

- `<leader>ii` — toggle indent scope
- `zR` `zM` `zK` — open/close folds via ufo.nvim
- `z1` `z2` `z3` `z4` `z5` — close folds at specific levels (1-5)
- `zz` — toggle fold under cursor

### Writing & Notes

- `<leader>nn` `<leader>nf` `<leader>nd` `<leader>nt` `<leader>nk` `<leader>nb` `<leader>nl` `<leader>nr` `<leader>no` — Obsidian note management
- `<leader>ir` `<leader>ih` — Iron REPL open/hide
- `<space>ix` `<space>if` `<space>il` `<space>i<CR>` `<space>i<space>` `<space>iq` `<space>ic` `<space>iR` — send code to REPL

### Miscellaneous

- `gs` — toggle Treesj
- `<leader>P` — paste clipboard image (img-clip)
- `go` — toggle outline
- `<leader>xx` `<leader>xX` `<leader>xl` `<leader>xL` `<leader>xs` `<leader>xq` `<leader>xt` `<leader>xT` — Trouble views
- `<leader>xm` `<leader>xM` — marks list
- `<leader>wm` — maximize window
- `gll` `gls` — insert log statements (timber)
- `<leader>zz` `<leader>zt` — Zen mode and Twilight
- `<leader>re` `<leader>rf` `<leader>rv` (visual) — LSP extract function / move / extract variable
- `<leader>rR` `<leader>rt` `<leader>rd` `<leader>rm` — Rust runnables, testables, debuggables, expand macro
- `<leader>mc` `<leader>mt` `<leader>mD` `<leader>mf` — Elixir mix compile / test / deps.get / format
- `<leader>tt` `<leader>tf` `<leader>ts` — neotest nearest / file / summary
- `S` `r` `<leader><leader>` — Flash motions
- `<leader>sr` `<leader>sR` — search and replace (GrugFar/SSR)
