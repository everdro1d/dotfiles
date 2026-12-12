#!/usr/bin/env bash

nix flake update $(jq -r '.nodes.root.inputs | keys[] | select(. != "nixpkgs" and . != "nixos" and . != "home-manager")' flake.lock)
