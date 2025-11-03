{ config, pkgs, ... }:

{
  imports =
    [
      <home-manager/nixos>
      ./hardware-configuration.nix
    ];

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
      default = 0;
    };
  };

  networking = {
    hostName = "nixos";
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
      allowedUDPPorts = [];
    };
  };

  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_CA.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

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
    shell = pkgs.kitty;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  services.getty.autologinUser = "everdro1d";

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
    sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };
    variables = {
      EDITOR = "nvim";
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs = import ../../nixos-programs.nix { inherit pkgs };
  services = import ../../nixos-services.nix { inherit pkgs };

  system.stateVersion = "25.05";
}
