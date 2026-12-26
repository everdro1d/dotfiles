{ inputs, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;
  inherit (config.nix-styles.colors) hex;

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

          userTheme = {
            colors = {
              primary = {
                foreground = hex.foreground;
                background = hex.background;
              };

              normal = {
                black   = hex.color0;
                red     = hex.color1;
                green   = hex.color2;
                yellow  = hex.color3;
                blue    = hex.color4;
                magenta = hex.color5;
                cyan    = hex.color6;
                white   = hex.color7;
              };

              bright = {
                black   = hex.color8;
                red     = hex.color9;
                green   = hex.color10;
                yellow  = hex.color11;
                blue    = hex.color12;
                magenta = hex.color13;
                cyan    = hex.color14;
                white   = hex.color15;
              };
            };

            # styles = {
            #   dialog_border            = mkBorderOption   "Border style for dialogs.";
            #   dialog_width             = mkStyleStrOption "Width of dialogs (Textual CSS unit)." "60";
            #   dialog_padding           = mkStyleStrOption "Padding for dialogs (Textual CSS units, e.g. \"1 2\")." "1 2";
            #   section_border           = mkBorderOption   "Border style for sections.";
            #   section_margin           = mkStyleStrOption "Margin for sections (Textual CSS units)." "1 2";
            #   section_padding          = mkStyleStrOption "Padding for sections (Textual CSS units)." "0 1";
            #   section_title_padding    = mkStyleStrOption "Padding for section titles (Textual CSS units)." "0 1";
            #   info_section_height      = mkStyleStrOption "Height of the info section (Textual CSS unit)." "5";
            #   input_height             = mkStyleStrOption "Height of input fields (Textual CSS unit)." "3";
            #   button_min_width         = mkStyleStrOption "Minimum width of buttons (Textual CSS unit)." "12";
            #   cursor_opacity           = mkStyleStrOption "Opacity of the cursor." "30%";
            #   hover_opacity            = mkStyleStrOption "Opacity on hover." "20%";
            #   title_text_style         = mkStyleStrOption "Text style for titles." "bold";
            #   section_title_text_style = mkStyleStrOption "Text style for section titles." "bold";
            # };
          };

        };
      }) users;
    };
  };
}
