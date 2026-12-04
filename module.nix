inputs: {
  config,
  wlib,
  lib,
  pkgs,
  ...
}: let
  plugin = name: config.nvim-lib.mkPlugin name inputs."plugins-${name}";
in {
  imports = [wlib.wrapperModules.neovim];

  config.settings.config_directory = "${lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [./init.lua ./lua];
  }}";
  config.settings.aliases = ["vim"];
  config.info.nixpkgs = "${pkgs.path}";
  config.hosts.python3.nvim-host.enable = false;
  config.hosts.node.nvim-host.enable = false;
  config.hosts.ruby.nvim-host.enable = false;

  config.specs.start = with pkgs.vimPlugins; [
    lze
    catppuccin-nvim
    mini-nvim
    plenary-nvim
    (nvim-treesitter.withPlugins (p:
      with p; [
        astro
        bash
        bibtex
        c
        comment
        css
        csv
        diff
        dockerfile
        eex
        elixir
        embedded_template
        erlang
        git_config
        git_rebase
        gitcommit
        gitignore
        go
        gomod
        graphql
        hcl
        heex
        html
        javascript
        jsdoc
        json
        json5
        just
        kdl
        latex
        lua
        luadoc
        make
        markdown
        markdown_inline
        nix
        printf
        proto
        python
        query
        regex
        ruby
        rust
        scss
        sql
        svelte
        terraform
        toml
        tsx
        typescript
        typst
        vim
        vimdoc
        xml
        yaml
      ]))
    nvim-treesitter-textobjects
    nvim-treesitter-context
    nvim-ts-autotag
    ts-comments-nvim
    rainbow-delimiters-nvim
    nvim-lspconfig
    blink-cmp
    friendly-snippets
    conform-nvim
    nvim-lint
    inc-rename-nvim
    tiny-inline-diagnostic-nvim
    rustaceanvim
    fzf-lua
    oil-nvim
    flash-nvim
    which-key-nvim
    grapple-nvim
    gitsigns-nvim
    git-conflict-nvim
    todo-comments-nvim
    nvim-ufo
    promise-async
    nvim-highlight-colors
    slimline-nvim
    tabby-nvim
    better-escape-nvim
    vim-sleuth
    vim-endwise
    vim-tmux-navigator
    nvim-bqf
    marks-nvim
    cloak-nvim
    (plugin "possession-nvim")
  ];

  config.specs.lazy = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      lazydev-nvim
      crates-nvim
      neotest
      neotest-elixir
      trouble-nvim
      treesj
      outline-nvim
      img-clip-nvim
      neogen
      zen-mode-nvim
      twilight-nvim
      grug-far-nvim
      ssr-nvim
      neogit
      codediff-nvim
      octo-nvim
      iron-nvim
      nvim-dap
      nvim-nio
      nvim-dap-ui
      nvim-dap-virtual-text
      nvim-dap-python
      obsidian-nvim
      render-markdown-nvim
      claudecode-nvim
      (plugin "timber-nvim")
    ];
  };

  config.runtimePkgs = with pkgs; [
    ripgrep
    fd
    fzf
    lazygit
    gh
    python3Packages.pylatexenc

    copilot-language-server
    lua-language-server
    nixd
    beamMinimalPackages.expert
    vtsls
    vscode-langservers-extracted
    basedpyright
    ruff
    rust-analyzer
    gopls
    astro-language-server
    svelte-language-server
    tailwindcss-language-server
    bash-language-server
    dockerfile-language-server
    harper
    markdown-oxide
    texlab
    tinymist

    stylua
    alejandra
    shfmt
    gofumpt
    biome
    prettierd
    typstyle
    yamlfix
    kdlfmt

    rstcheck
    vale
    stylelint
    hadolint
  ];
}
