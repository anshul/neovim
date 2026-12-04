# Contributors Guide

This file provides guidance to all human and AI agents when working with code in this repository.

## Repository Overview

An AI-first Neovim configuration built with Nix ([nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules)) and plain Lua. It targets
Elixir, Ruby, TypeScript, Python and Rust, uses GitHub Copilot through Neovim 0.12's built-in inline completion, and Claude Code through claudecode.nvim.

## Essential Commands

```bash
nix develop        # dev shell with just, formatters and pre-commit hooks
just run           # nix run .#nvim
just build         # nix build .#nvim
just check         # nix flake check: smoke test + formatting hooks
just smoke         # only the smoke test
just startuptime   # print startup time 5 times
just fix           # alejandra, stylua, prettier
just update        # nix flake update
```

### Testing

- `tests/smoke.lua` runs inside the built editor (`nix flake check`). It opens every file in `tests/fixtures/`, checks treesitter highlighting and core
  keymaps, and loads every lazy plugin. Any `ERROR` notification fails the check.
- Add a fixture to `tests/fixtures/` when adding a language, and add new lazy plugins to the list in `tests/smoke.lua`.

## Architecture

```text
flake.nix            # inputs, packages, checks, dev shell
module.nix           # plugins (specs.start / specs.lazy) and runtime tools (LSPs, formatters, linters)
init.lua             # leader, vim.loader, requires nvim
lua/nvim/
├── init.lua         # module order
├── options.lua      # editor options
├── theme.lua        # catppuccin
├── ui.lua           # mini.icons/notify/indentscope/starter, diagnostics, slimline, which-key
├── tabline.lua      # tabby
├── folding.lua      # nvim-ufo and z-keys
├── editing.lua      # mini.ai/surround/move/operators/pairs, flash, grapple, oil
├── treesitter.lua   # vim.treesitter.start, textobjects, context, autotag
├── lsp.lua          # servers, conform, nvim-lint, Copilot inline completion
├── completion.lua   # blink.cmp, <Tab> accepts Copilot
├── languages.lua    # rustaceanvim, crates, Elixir mix keymaps
├── git.lua          # gitsigns, git-conflict, neogit, codediff, octo
├── pickers.lua      # fzf-lua and custom pickers
├── tools.lua        # lazy-loaded tools (lze specs), terminal and file helpers
├── keymaps.lua      # all global keymaps
└── autocmds.lua     # autocommands, large-file guard
tests/               # smoke.lua and fixtures
```

### Key Technical Decisions

- **Loading**: plugins a normal session uses load at startup. Only heavy, occasional tools are lazy (lze) and listed in `specs.lazy` in `module.nix`.
- **Plugins** come from nixpkgs `vimPlugins` so they come from the binary cache. Only plugins missing from nixpkgs are flake inputs (`plugins-<name>`).
- **Toolchains** (Elixir/Erlang, Ruby, Rust, Go, Node) are not bundled. Projects provide them; Nix tools are appended to `PATH`, so project versions win.
- **Completion**: blink.cmp for the menu, Copilot for inline suggestions.
- **Pickers**: fzf-lua. **Notifications/indent/dashboard/icons**: mini.nvim.

### Unique Behaviors

- **Clipboard**: vim registers by default, not the system clipboard. `Shift+Cmd+V` / `Shift+Ctrl+V` paste and `Cmd+Shift+C` / `Ctrl+Shift+C` copy.
- **Notifications** are also appended to `stdpath('state')/notify.log`.
- **Obsidian**: vault at `~/Documents/Obsidian`.

## Development Guidelines

### Code Style

- **Lua**: 2-space indentation, single quotes, no call parentheses (stylua.toml)
- **Nix**: alejandra
- **NO COMMENTS** unless explicitly requested

### Commit Standards

Use Conventional Commits: `feat:`, `fix:`, `perf:`, `refactor:`, `docs:`, `test:`, `chore:`.

### Common Workflows

- **Add a plugin**: add it to `specs.start` or `specs.lazy` in `module.nix`, configure it in the matching `lua/nvim/` module, run `just check`.
- **Add a language**: add the server/formatter to `runtimePkgs` in `module.nix`, enable it in `lua/nvim/lsp.lua`, add a parser to the treesitter list and a
  fixture to `tests/fixtures/`.
- **Change keymaps**: edit `lua/nvim/keymaps.lua` (or the plugin's lze `keys`) and update the README keyboard shortcuts.

## Performance Targets

- Startup under 100 ms with no deferred work after the first screen.
- File opening under 50 ms for files under 1 MB; files over 1 MB skip treesitter, folding and indent scope.

> This file is also symlinked as `AGENTS.md` and `CLAUDE.md`.
