{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.applications.neovim;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.neovim.enable = mkEnableOption "Enable and setup Neovim";

  config = mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      defaultEditor = true;
    };

    environment = {
      interactiveShellInit = ''
        nvim_cd() {
          local tmp_file="''${XDG_RUNTIME_DIR:-/tmp}/nvim_cwd_''${USER}"
          local nvim_cwd=""

          nvim "$@"

          if [ -f "$tmp_file" ]; then
            nvim_cwd=$(cat "$tmp_file" 2>/dev/null)
            if [ -n "$nvim_cwd" ] && [ -d "$nvim_cwd" ]; then
              cd "$nvim_cwd"
            fi
            rm -f "$tmp_file"
          fi
        }
      '';
      shellAliases = {
        update-nvim = "nix flake update neovim-dotfiles --flake $FLAKE";

        neogit = "nvim -c Neogit";
        codediff = "nvim -c CodeDiff";

        ncd = "nvim_cd .";
        ":q" = "exit";
        v = "nvim";
      };
    };

    home-manager = {
      sharedModules = [
        inputs.neovim-dotfiles.homeManagerModules.default
      ];

      users = mapAttrs (_username: _u: {
        programs.neovim = {
          enable = true;
          withRuby = false;
          withPython3 = false;

          extraPackages = with pkgs; [
            # functionality and formatting
            ripgrep
            fd
            gcc
            tree-sitter

            # lsp
            statix
            deadnix
            nixfmt
          ];
        };

        xdg.configFile."statix/statix.toml".text = ''
          disabled = [
            "manual_inherit_from",
          ]
        '';
      }) users;
    };
  };
}
