{ config, lib, ... }:
let
  inherit (lib) findFirst mapAttrsToList;
  users = config.dro1dSystems.system.users.users;
  adminUser =
    findFirst (u: u.trusted) { name = "root"; } # fallback
      (mapAttrsToList (name: value: value // { name = name; }) users);

  homeDir = if adminUser.name == "root" then "/root" else "/home/${adminUser.name}";
  flakePath = "${homeDir}/dotfiles";
in
{

  environment = {
    variables = { };
    sessionVariables = {
      FLAKE = flakePath;
    };
    shellAliases = {
      rebuild-switch = "sudo nixos-rebuild switch --flake $FLAKE/#${config.networking.hostName}";
      rebuild-boot   = "sudo nixos-rebuild boot --flake $FLAKE/#${config.networking.hostName}";
    };
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;

      keep-outputs = true;
      keep-derivations = true;
    };

    # prefer nh clean
    gc.automatic = false;
  };

  boot.tmp.cleanOnBoot = true;

  programs.nh = {
    enable = true;

    clean = {
      enable = true;

      dates = "weekly";

      # keep generations made in the last 4 days,
      # keep a minimum of 3 no matter age.
      extraArgs = "--keep-since 4d --keep 3";
    };

    flake = "$FLAKE";
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [ ];

      # redundant when allowUnfree is true.
      #allowUnfreePredicate = pkg: builtins.elem (getName pkg) [];
    };
  };
}
