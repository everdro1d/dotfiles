{ config, lib, pkgs, home-manager, ... }:

let
  common-session-variables = import ../../nixos-common-session-variables.nix;
in
{
  boot.loader = {
    timeout = 10;
    grub = {
      enable = true;
      device = "/dev/sda";
      useOSProber = true;
      default = 0;
    };
  };

  networking = {
    hostName = "nixos-virtualbox";
    enableIPv6 = true;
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
      nerd-fonts.jetbrains-mono
      nerd-fonts.noto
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
      pulseaudio = true;
      permittedInsecurePackages = [];
      allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [];
    };
  };

  environment = {
    sessionVariables = common-session-variables // {
      # machine specific session vars here
    };
    variables = {
      # machine specific vars here
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than +3";
  };

  security = import ../../nixos-security.nix { inherit pkgs; };

  services = import ../../nixos-services.nix { inherit config pkgs; };

  system.stateVersion = "25.05";
}
