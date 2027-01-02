{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.tools.fzf;
  users = config.dro1dSystems.system.users.users;

  useBat = if config.dro1dSystems.tools.bat.enable then "bat" else "cat";
in
{
  options.dro1dSystems.tools.fzf.enable = mkEnableOption "Enable fzf.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        fzf
      ];

      shellAliases = {
        "ff" =
          "fzf --preview=\"test -f {} && ${useBat} {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\"";
      };
    };

    home-manager.users = mapAttrs (username: _u: {
      programs.fzf =
        let
          shell =
            if config.users.users.${username}.shell != null then
              config.users.users.${username}.shell
            else
              pkgs.bash;
        in
        {
          enable = true;

          defaultOptions = [
            "--height=70%"
            "--layout=reverse"
            "--border"
            "--info inline"
          ];

          tmux = mkIf config.dro1dSystems.tools.tmux.enable {
            enableShellIntegration = true;
          };

          enableBashIntegration = shell == pkgs.bash;
          enableZshIntegration = shell == pkgs.zsh;
          enableFishIntegration = shell == pkgs.fish;

          fileWidget.options = [
            "--preview=\"test -f {} && ${useBat} {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\""
          ];

          changeDirWidget.options = [
            "--preview=\"test -d {} && ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\" || ${useBat} {}"
          ];

          # requires restarting hyprland session to take effect.
          # - hyprland(uwsm) sources all vars on session launch
          #   and doesnt update them on rebuild. idk how to fix
          #   this yet.
          colors = {
            fg = colors.hex.foreground;
            bg = colors.hex.background;
            hl = colors.hex.color4;

            "fg+" = colors.hex.selection-foreground;
            "bg+" = colors.hex.selection-background;
            "hl+" = colors.hex.color12;

            info    = colors.hex.color8;
            prompt  = colors.hex.color16;
            pointer = colors.hex.color16;

            marker  = colors.hex.color4;
            spinner = colors.hex.color16;
            header  = colors.hex.color5;
          };
        };
    }) users;
  };
}
