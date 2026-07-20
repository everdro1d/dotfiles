{ self, stateVersion, inputs, pkgs, lib, ... }:
{
  networking.networkmanager.dispatcherScripts = [
    {
      source = pkgs.writeShellScript "network-notifier" (builtins.readFile (self + /utils/network-notifier));
      type = "basic";
    }
  ];

  powerManagement = {
    enable = true;
  };

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.noto
  ];

  users.users.everdro1d = {
    extraGroups = [ "render" "input" "audio" "video" ]; # merges with base
  };

  nixpkgs = {
    config = {
      allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
        "steam"
        "steam-unwrapped"
      ];
    };
  };

  environment = {
    sessionVariables = {
      # machine specific session vars here
      NIXOS_OZONE_WL = "1";
      PROTON_PASS_LINUX_KEYRING = "dbus";
    };
  };

  xdg.mime.defaultApplications = {
    "image/*" = "qimgv.desktop";
    "application/pdf" = "org.qutebrowser.qutebrowser.desktop";
  };

  system.stateVersion = stateVersion;
}
