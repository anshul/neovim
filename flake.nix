{
  description = "An opinionated Nix Neovim configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    wrappers = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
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
    pre-commit-hooks,
    ...
  } @ inputs: let
    forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.all;
    module = nixpkgs.lib.modules.importApply ./module.nix inputs;
    wrapper = wrappers.lib.evalModule module;
  in {
    wrapperModules = {
      nvim = module;
      default = self.wrapperModules.nvim;
    };

    wrappers = {
      nvim = wrapper.config;
      default = self.wrappers.nvim;
    };

    overlays = {
      nvim = final: _prev: {
        nvim = self.wrappers.nvim.wrap {pkgs = final;};
      };
      default = self.overlays.nvim;
    };

    nixosModules = {
      nvim = wrappers.lib.getInstallModule {
        name = "nvim";
        value = module;
      };
      default = self.nixosModules.nvim;
    };

    homeModules = {
      nvim = self.nixosModules.nvim;
      default = self.homeModules.nvim;
    };

    packages = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      nvim = self.wrappers.nvim.wrap {inherit pkgs;};
      default = self.packages.${system}.nvim;
    });

    checks = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      nvim = self.packages.${system}.nvim;
    in {
      pre-commit-check = pre-commit-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          shellcheck.enable = true;
          markdownlint.enable = true;
          alejandra.enable = true;
          stylua.enable = true;
          prettier.enable = true;
        };
      };

      nvim-smoke = let
        smokeScript = pkgs.writeText "nvim-smoke.lua" ''
          local errors = {}
          local orig_notify = vim.notify
          vim.notify = function(msg, level, opts)
            if level == vim.log.levels.ERROR then
              table.insert(errors, tostring(msg))
            end
            return orig_notify(msg, level, opts)
          end

          if vim.g.mapleader ~= ' ' then
            table.insert(errors, 'init.lua did not run (mapleader not space)')
          end

          local required_modules = {
            'mini.icons',
            'mini.notify',
            'mini.bufremove',
            'mini.indentscope',
            'mini.starter',
            'fzf-lua',
            'blink.cmp',
            'ufo',
            'flash',
            'trouble',
            'which-key',
            'oil',
            'grapple',
            'tabby',
            'slimline',
            'claudecode',
            'codediff',
            'conform',
            'lint',
            'lze',
            'gitsigns',
          }
          for _, mod in ipairs(required_modules) do
            local ok, err = pcall(require, mod)
            if not ok then
              table.insert(errors, 'require failed for ' .. mod .. ': ' .. tostring(err))
            end
          end

          local lze = require 'lze'
          local lazy_plugins = {
            'nvim-dap',
            'neogit',
            'octo.nvim',
            'obsidian.nvim',
            'iron.nvim',
            'grug-far.nvim',
          }
          for _, name in ipairs(lazy_plugins) do
            local found = vim.fn.globpath(vim.o.packpath, 'pack/*/opt/' .. name, true, true)
            if #found == 0 then
              table.insert(errors, 'lazy plugin missing from opt/: ' .. name)
            else
              local ok, err = pcall(lze.trigger_load, name)
              if not ok then
                table.insert(errors, 'lazy load failed for ' .. name .. ': ' .. tostring(err))
              end
            end
          end

          local expected_keymaps = {
            { 'n', 'S', 'Flash treesitter' },
            { 'n', '<C-o>', 'File finder' },
            { 'n', '<C-f>', 'Grep search' },
            { 'n', '<C-p>', 'Git finder' },
            { 'n', '<C-b>', 'Buffer finder' },
            { 'n', 'zK', 'Peek fold or hover' },
            { 'n', '<leader>gd', 'CodeDiff' },
          }
          for _, km in ipairs(expected_keymaps) do
            local found = vim.fn.maparg(km[2], km[1], false, true)
            if not found or vim.tbl_isempty(found) then
              table.insert(errors, 'missing keymap ' .. km[1] .. ' ' .. km[2])
            end
          end

          local sample_files = {
            { path = vim.env.HOME .. '/work/sample.ex', lang = 'elixir' },
            { path = vim.env.HOME .. '/work/sample.rb', lang = 'ruby' },
            { path = vim.env.HOME .. '/work/sample.ts', lang = 'typescript' },
            { path = vim.env.HOME .. '/work/sample.py', lang = 'python' },
            { path = vim.env.HOME .. '/work/sample.rs', lang = 'rust' },
          }
          for _, item in ipairs(sample_files) do
            vim.cmd.edit(item.path)
            vim.wait(100)
            local ok, parser = pcall(vim.treesitter.get_parser, 0, item.lang)
            if not ok or not parser then
              table.insert(errors, 'treesitter parser missing for ' .. item.lang)
            end
            if vim.v.errmsg ~= "" then
              table.insert(errors, 'errmsg on ' .. item.path .. ': ' .. vim.v.errmsg)
              vim.v.errmsg = ""
            end
          end

          if #errors > 0 then
            for _, e in ipairs(errors) do
              io.stderr:write('ERROR: ' .. e .. '\n')
            end
            vim.cmd 'cquit 1'
          end
          io.stdout:write 'All headless checks passed!\n'
        '';
      in
        pkgs.runCommand "nvim-smoke-check" {
          nativeBuildInputs = [pkgs.git];
        } ''
          export HOME=$(mktemp -d)
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_DATA_HOME="$HOME/.local/share"
          export XDG_STATE_HOME="$HOME/.local/state"
          export XDG_CACHE_HOME="$HOME/.cache"
          mkdir -p "$HOME/work"

          cat > "$HOME/work/sample.ex" <<'EOF'
          defmodule Demo do
            def greet(name), do: "Hello, #{name}"
          end
          EOF
          cat > "$HOME/work/sample.rb" <<'EOF'
          class Demo
            def greet(name)
              "Hello, #{name}"
            end
          end
          EOF
          cat > "$HOME/work/sample.ts" <<'EOF'
          export function greet(name: string): string {
            return `Hello, ''${name}`
          }
          EOF
          cat > "$HOME/work/sample.py" <<'EOF'
          def greet(name: str) -> str:
              return f"Hello, {name}"
          EOF
          cat > "$HOME/work/sample.rs" <<'EOF'
          pub fn greet(name: &str) -> String {
              format!("Hello, {name}")
          }
          EOF

          STARTUP_LOG="$HOME/startuptime.log"
          STARTUP_ERR="$HOME/startup.err"
          ${nvim}/bin/nvim --headless --startuptime "$STARTUP_LOG" -c "qa!" 2>"$STARTUP_ERR"
          if [ -s "$STARTUP_ERR" ]; then
            echo "Startup stderr was non-empty:"
            cat "$STARTUP_ERR"
            exit 1
          fi
          STARTUP_MS=$(awk '/NVIM STARTED/ { print $1 }' "$STARTUP_LOG" | tail -n 1)
          echo "Startup time: ''${STARTUP_MS} ms"
          awk -v ms="$STARTUP_MS" 'BEGIN { if (ms + 0 > 350) { print "Startup exceeded 350ms budget: " ms "ms"; exit 1 } }'

          SMOKE_ERR="$HOME/smoke.err"
          ${nvim}/bin/nvim --headless -c "luafile ${smokeScript}" -c "qa!" 2>"$SMOKE_ERR"
          if [ -s "$SMOKE_ERR" ]; then
            echo "Smoke stderr was non-empty:"
            cat "$SMOKE_ERR"
            exit 1
          fi

          mkdir -p "$out"
          echo "''${STARTUP_MS}" > "$out/startup_ms"
        '';
    });

    devShells = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      default = pkgs.mkShell {
        name = "nvim-dev";
        packages = with pkgs; [
          just
          gh
          (writeShellScriptBin "build" ''
            nix build .#nvim "$@"
          '')
          (writeShellScriptBin "run" ''
            nix run .#nvim "$@"
          '')
        ];
        buildInputs = self.checks.${system}.pre-commit-check.enabledPackages;
        shellHook = ''
          ${self.checks.${system}.pre-commit-check.shellHook}
        '';
      };
    });
  };
}
