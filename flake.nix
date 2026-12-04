{
  description = "An opinionated AI-first Nix Neovim configuration";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    wrappers = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plugins-possession-nvim = {
      url = "github:jedrzejboczar/possession.nvim";
      flake = false;
    };
    plugins-timber-nvim = {
      url = "github:Goose97/timber.nvim";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    wrappers,
    ...
  } @ inputs: let
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
    forAllSystems = f:
      nixpkgs.lib.genAttrs systems (system:
        f (import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }));
    module = nixpkgs.lib.modules.importApply ./module.nix inputs;
    wrapper = wrappers.lib.evalModule module;
    hooks = pkgs:
      inputs.git-hooks.lib.${pkgs.system}.run {
        src = ./.;
        hooks = {
          alejandra.enable = true;
          stylua.enable = true;
          markdownlint.enable = true;
          prettier.enable = true;
        };
      };
  in {
    wrapperModules.default = module;

    packages = forAllSystems (pkgs: rec {
      nvim = wrapper.config.wrap {inherit pkgs;};
      default = nvim;
    });

    overlays.default = final: _: {nvim = wrapper.config.wrap {pkgs = final;};};

    nixosModules.default = wrappers.lib.getInstallModule {
      name = "nvim";
      value = module;
    };
    homeModules.default = self.nixosModules.default;

    checks = forAllSystems (pkgs: {
      pre-commit-check = hooks pkgs;
      smoke = pkgs.runCommand "nvim-smoke" {nativeBuildInputs = [self.packages.${pkgs.system}.nvim pkgs.git];} ''
        export HOME=$TMPDIR XDG_CONFIG_HOME=$TMPDIR/config XDG_DATA_HOME=$TMPDIR/data XDG_STATE_HOME=$TMPDIR/state XDG_CACHE_HOME=$TMPDIR/cache
        cp -r ${./tests/fixtures} fixtures
        chmod -R u+w fixtures
        SMOKE_DIR=fixtures nvim --headless -c 'luafile ${./tests/smoke.lua}' -c 'qa!' 2> stderr
        if [ -s stderr ]; then cat stderr; exit 1; fi
        nvim --headless --startuptime startup.log -c 'qa!'
        ms=$(awk '/NVIM STARTED/ {print int($1)}' startup.log)
        echo "startup: ''${ms:-none} ms"
        if [ -z "$ms" ] || [ "$ms" -ge 500 ]; then exit 1; fi
        touch $out
      '';
    });

    devShells = forAllSystems (pkgs: {
      default = pkgs.mkShell {
        packages = [pkgs.just self.packages.${pkgs.system}.nvim];
        buildInputs = (hooks pkgs).enabledPackages;
        shellHook = (hooks pkgs).shellHook;
      };
    });
  };
}
