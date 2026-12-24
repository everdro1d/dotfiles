{ inputs, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.applications.gazelle;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.gazelle.enable = mkEnableOption "Enable and setup gazelle";

  config = mkIf cfg.enable {

    home-manager = {
      sharedModules = [
        inputs.gazelle.homeModules.gazelle
      ];

      users = mapAttrs (username: u: {
        home.packages = [ inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default ];

        programs.gazelle = {
          enable = true;

          settings = {
            theme = if (config.nix-styles.isDark) then "catppuccin-mocha" else "atom-one-light";
          };
        };
      }) users;
    };
  };
}
