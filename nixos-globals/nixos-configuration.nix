{ self, lib, pkgs, hostName, ... }:

{
  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_CA.UTF-8";

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      corefonts
    ];
  };

  environment = {
    sessionVariables = {
      # global session vars here
      PROJECTS = "$HOME/project";
      NIX_DOTFILES = "$HOME/nix-dotfiles";
    };
  };
}
