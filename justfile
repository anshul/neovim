set shell := ["bash", "-u", "-o", "pipefail", "-c"]

default:
    @just --list

alias r := run
alias b := build

build:
    nix build .#nvim

run:
    nix run .#

show:
    nix flake show

update:
    nix flake update

check:
    nix flake check --print-build-logs

smoke:
    nix build ".#checks.$(nix eval --raw --impure --expr builtins.currentSystem).nvim-smoke" --print-build-logs

size:
    nix path-info -Sh .#nvim

lint:
    pre-commit run --all-files

logs:
    #!/usr/bin/env bash
    logdir="$HOME/.local/state/nvim"
    if [ -d "$logdir" ]; then
        for log in "$logdir"/*.log "$logdir"/log; do
            if [ -f "$log" ]; then
                echo "--- $(basename "$log") ---"
                cat "$log" || echo "Unable to read $log"
                echo
            fi
        done
    else
        echo "Log directory not found: $logdir"
    fi

clear_logs:
    #!/usr/bin/env bash
    logdir="$HOME/.local/state/nvim"
    if [ -d "$logdir" ]; then
        rm -f "$logdir"/*.log "$logdir"/log
        echo "Logs cleared from $logdir"
    else
        echo "Log directory not found: $logdir"
    fi

fix:
    set -x
    alejandra .
    prettier --write --prose-wrap always --print-width 160 **/*.md
    markdownlint -f *.md --ignore node_modules
    stylua .
