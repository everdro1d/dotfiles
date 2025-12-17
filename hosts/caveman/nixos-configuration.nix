{ config, lib, pkgs, home-manager, ... }:

let
  common-session-variables = import ../../nixos-common-session-variables.nix;
in
{
  boot.loader = {
    timeout = 10;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      device = "nodev";
      useOSProber = true;
      efiSupport = true;
      default = 2;
    };
  };

  networking = {
    hostName = "nixos-caveman";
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

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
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
    extraGroups = [ "networkmanager" "wheel" "input" "audio" "video" ];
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
    systemPackages = import ../../nixos-packages.nix { inherit pkgs; };
    sessionVariables = common-session-variables // {
      NIXOS_OZONE_WL = "1";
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

  programs = import ../../nixos-programs.nix { inherit config lib pkgs; };
  services = import ../../nixos-services.nix { inherit config pkgs; };

  system.stateVersion = "25.05";
}
