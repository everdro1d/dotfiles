{ self, lib, pkgs, hostName, ... }:

{
  boot = {
    tmp.cleanOnBoot = true;

    loader = {
      grub = { # may not use grub but these should be defaults
        configurationLimit = 30;
      };
    };
  };

  networking = {
    hostName = "${hostName}";
    enableIPv6 = true;
    nftables.enable = true;

    networkmanager = {
      enable = true;
      insertNameservers = [
        "9.9.9.9"
        "149.112.112.112"
        "2620:fe::fe"
        "2620:fe::9"
      ];
    };

    firewall = {
      enable = true;
      allowPing = false;

      allowedTCPPorts = [];
      allowedTCPPortRanges = [];

      allowedUDPPorts = [];
      allowedUDPPortRanges = [];
    };
  };

  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_CA.UTF-8";

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      corefonts
    ];
  };

  users.users.everdro1d = {
    isNormalUser = true;
    description = "everdro1d";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [];
      allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [];
    };
  };

  environment = {
    sessionVariables = {
      # global session vars here
      EDITOR = "nvim";
      PROJECTS = "$HOME/project";
      NIX_DOTFILES = "$HOME/.nix-dotfiles";
      HISTCONTROL = "ignoreboth";
    };

    variables = {
      # global vars here
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 3d";
  };
}
