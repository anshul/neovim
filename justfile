set shell := ["bash", "-u", "-o", "pipefail", "-c"]

default:
    @just --list

alias r := run
alias b := build

build:
    nix build .#nvim

run *args:
    nix run .#nvim -- {{ args }}

check:
    nix flake check -L

smoke:
    nix build .#checks.$(nix eval --raw --impure --expr builtins.currentSystem).smoke -L

startuptime:
    #!/usr/bin/env bash
    nix build .#nvim
    for i in 1 2 3 4 5; do ./result/bin/nvim --headless --startuptime /dev/stdout +q | grep 'NVIM STARTED'; done

update:
    nix flake update

lint:
    pre-commit run --all-files

fix:
    alejandra .
    stylua .
    prettier --write --prose-wrap always --print-width 160 '**/*.md'
