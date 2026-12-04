inputs: {
  config,
  wlib,
  lib,
  pkgs,
  ...
}: let
  treesitterWithGrammars = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p:
      with p; [
        astro
        bash
        c
        css
        diff
        dockerfile
        eex
        elixir
        gitcommit
        gitignore
        go
        gomod
        heex
        html
        javascript
        json
        kdl
        lua
        luadoc
        markdown
        markdown_inline
        nix
        python
        query
        regex
        ruby
        rust
        scss
        sql
        svelte
        toml
        tsx
        typescript
        typst
        vim
        vimdoc
        yaml
      ]
  );

  timber-nvim = config.nvim-lib.mkPlugin "timber-nvim" inputs.plugins-timber-nvim;
in {
  imports = [wlib.wrapperModules.neovim];

  config.settings.config_directory = "${lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./init.lua
      ./lua
    ];
  }}";

  config.settings.aliases = ["vim"];

  config.hosts.python3.nvim-host.enable = false;
  config.hosts.node.nvim-host.enable = false;
  config.hosts.ruby.nvim-host.enable = false;
  config.hosts.perl.nvim-host.enable = false;

  config.info.nixpkgsPath = "${pkgs.path}";

  config.runtimePkgs = with pkgs; [
    ripgrep
    fd
    fzf
    lazygit
    gh
    nodejs

    # LSPs
    lua-language-server
    gopls
    basedpyright
    ruff
    nixd
    astro-language-server
    bash-language-server
    dockerfile-language-server
    vscode-langservers-extracted
    yaml-language-server
    harper
    texlab
    markdown-oxide
    vtsls
    svelte-language-server
    tailwindcss-language-server
    tinymist
    beamPackages.expert
    copilot-language-server

    # Formatters
    stylua
    alejandra
    shfmt
    gofumpt
    biome
    prettierd
    typstyle
    kdlfmt

    # Linters
    vale
    stylelint
    hadolint
  ];

  config.specs.startup = {
    lazy = false;
    data = with pkgs.vimPlugins; [
      lze
      mini-nvim
      catppuccin-nvim
      fzf-lua
      nvim-lspconfig
      treesitterWithGrammars
      nvim-treesitter-textobjects
      nvim-treesitter-context
      nvim-ts-autotag
      ts-comments-nvim
      blink-cmp
      friendly-snippets
      lazydev-nvim
      conform-nvim
      nvim-lint
      inc-rename-nvim
      promise-async
      nvim-ufo
      tabby-nvim
      slimline-nvim
      gitsigns-nvim
      codediff-nvim
      git-conflict-nvim
      grapple-nvim
      oil-nvim
      flash-nvim
      which-key-nvim
      trouble-nvim
      tiny-inline-diagnostic-nvim
      nvim-highlight-colors
      rainbow-delimiters-nvim
      better-escape-nvim
      nvim-autopairs
      treesj
      todo-comments-nvim
      outline-nvim
      lspkind-nvim
      neogen
      vim-sleuth
      vim-matchup
      vim-repeat
      vim-endwise
      vim-tmux-navigator
      render-markdown-nvim
      zen-mode-nvim
      twilight-nvim
      claudecode-nvim
      rustaceanvim
      crates-nvim
      cloak-nvim
      marks-nvim
      nvim-bqf
      plenary-nvim
      refactoring-nvim
      ssr-nvim
      img-clip-nvim
      timber-nvim
    ];
  };

  config.specs.lazy = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      nvim-dap
      nvim-dap-ui
      nvim-dap-python
      nvim-dap-virtual-text
      neogit
      octo-nvim
      obsidian-nvim
      iron-nvim
      grug-far-nvim
    ];
  };
}
