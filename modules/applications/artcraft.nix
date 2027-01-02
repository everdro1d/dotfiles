{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption optional optionalAttrs;

  cfg = config.dro1dSystems.applications.artcraft;
  inherit (cfg)
    pdfcraft
    wordcraft
    gridcraft
    deckcraft
    photocraft
    filmcraft
    soundcraft
    figcraft
    ;
in
{
  options.dro1dSystems.applications.artcraft = {
    # general use
    pdfcraft.enable = mkEnableOption "enable pdfcraft";

    # office
    wordcraft.enable = mkEnableOption "enable wordcraft";
    gridcraft.enable = mkEnableOption "enable gridcraft";
    deckcraft.enable = mkEnableOption "enable deckcraft";

    # creative stuff
    photocraft.enable = mkEnableOption "enable photocraft";
    filmcraft.enable  = mkEnableOption "enable filmcraft";
    soundcraft.enable = mkEnableOption "enable soundcraft";
    figcraft.enable   = mkEnableOption "enable figcraft";
  };

  config = {
    environment.systemPackages = builtins.concatLists [
      # general use
      (optional pdfcraft.enable pkgs.pdfcraft)

      # office
      (optional wordcraft.enable pkgs.wordcraft)
      (optional gridcraft.enable pkgs.gridcraft)
      (optional deckcraft.enable pkgs.deckcraft)

      # creative stuff
      (optional photocraft.enable pkgs.photocraft)
      (optional filmcraft.enable pkgs.filmcraft)
      (optional soundcraft.enable pkgs.soundcraft)
      (optional figcraft.enable pkgs.figcraft)
    ];

    xdg.mime.defaultApplications =
      { }
      # general use -----------------------------------------------------------
      // optionalAttrs pdfcraft.enable {
        "application/pdf" = "ai.storyteller.pdfcraft.desktop";
      }

      # office ----------------------------------------------------------------

      # wordcraft
      // optionalAttrs wordcraft.enable {
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" =
          "ai.storyteller.wordcraft.desktop";
        "application/vnd.openxmlformats-officedocument.wordprocessingml.template" =
          "ai.storyteller.wordcraft.desktop";
        "application/vnd.ms-word.document.macroEnabled.12" = "ai.storyteller.wordcraft.desktop";
        "application/vnd.ms-word.template.macroEnabled.12" = "ai.storyteller.wordcraft.desktop";
        "application/vnd.oasis.opendocument.text" = "ai.storyteller.wordcraft.desktop";
        "application/msword-template" = "ai.storyteller.wordcraft.desktop";
        "application/msword" = "ai.storyteller.wordcraft.desktop";
        "application/rtf" = "ai.storyteller.wordcraft.desktop";
        "text/rtf" = "ai.storyteller.wordcraft.desktop";
      }

      # gridcraft
      // optionalAttrs gridcraft.enable {
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" =
          "ai.storyteller.gridcraft.desktop";
        "application/vnd.ms-excel.sheet.binary.macroEnabled.12" = "ai.storyteller.gridcraft.desktop";
        "application/vnd.ms-excel.sheet.macroEnabled.12" = "ai.storyteller.gridcraft.desktop";
        "application/vnd.oasis.opendocument.spreadsheet" = "ai.storyteller.gridcraft.desktop";
        "text/tab-separated-values" = "ai.storyteller.gridcraft.desktop";
        "text/csv" = "ai.storyteller.gridcraft.desktop";
      }

      # deckcraft
      // optionalAttrs deckcraft.enable {
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" =
          "ai.storyteller.deckcraft.desktop";
        "application/vnd.openxmlformats-officedocument.presentationml.slideshow" =
          "ai.storyteller.deckcraft.desktop";
        "application/vnd.openxmlformats-officedocument.presentationml.template" =
          "ai.storyteller.deckcraft.desktop";
        "application/vnd.ms-powerpoint" = "ai.storyteller.deckcraft.desktop";
        "application/x-deckcraft" = "ai.storyteller.deckcraft.desktop";
      }

      # creative --------------------------------------------------------------

      # photocraft
      // optionalAttrs photocraft.enable {
        "image/vnd.adobe.photoshop" = "ai.storyteller.photocraft.desktop";
        "application/x-photocraft" = "ai.storyteller.photocraft.desktop";
        "application/x-krita" = "ai.storyteller.photocraft.desktop";
        "image/x-paintnet" = "ai.storyteller.photocraft.desktop";
        "image/openraster" = "ai.storyteller.photocraft.desktop";
        "image/x-psd" = "ai.storyteller.photocraft.desktop";
        "image/x-psb" = "ai.storyteller.photocraft.desktop";
      }

      # filmcraft
      // optionalAttrs filmcraft.enable {
        "application/x-filmcraft" = "ai.storyteller.filmcraft.desktop";
      }

      # soundcraft
      // optionalAttrs soundcraft.enable {
        "application/x-soundcraft-session" = "ai.storyteller.soundcraft.desktop";
      }

      # figcraft
      // optionalAttrs figcraft.enable {
        "x-scheme-handler/figcraft" = "ai.storyteller.figcraft.desktop";
        "application/x-fig-design" = "ai.storyteller.figcraft.desktop";
        "application/x-jam-board" = "ai.storyteller.figcraft.desktop";
        "application/x-figcraft" = "ai.storyteller.figcraft.desktop";
        "application/x-sketch" = "ai.storyteller.figcraft.desktop";
      }; # end of xdg.mime.defaultApplications
  };
}
