{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types; # mapAttrs

  cfg = config.dro1dSystems.desktop.fonts;
  # users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.desktop.fonts = {
    default = {
      package = mkOption {
        type = types.package;
        default = pkgs.nerd-fonts.jetbrains-mono;
        defaultText = lib.literalExpression "pkgs.nerd-fonts.jetbrains-mono";
        description = "Font package (fonts.packages)";
      };

      size = mkOption {
        type = types.int;
        default = 12;
        description = "Font size.";
      };

      name = mkOption {
        type = types.str;
        default = "JetBrains Mono Nerd Font";
        description = "Font name in package.";
      };
    };

    terminal = {
      package = mkOption {
        type = types.package;
        default = cfg.default.package;
        defaultText = lib.literalExpression "config.dro1dSystems.desktop.fonts.default.package";
        description = "Font package (fonts.packages).";
      };

      size = mkOption {
        type = types.int;
        default = cfg.default.size;
        defaultText = lib.literalExpression "config.dro1dSystems.desktop.fonts.default.size";
        description = "Font size.";
      };

      name = mkOption {
        type = types.str;
        default = cfg.default.name;
        defaultText = lib.literalExpression "config.dro1dSystems.desktop.fonts.default.name";
        description = "Font name in package.";
      };

      isNerdFont = mkOption {
        type = types.bool;
        default = lib.hasPrefix "nerd-fonts-" (cfg.terminal.package.pname or "");
        defaultText = lib.literalExpression "lib.hasPrefix \"nerd-fonts-\" (config.dro1dSystems.desktop.fonts.terminal.package.pname or \"\")";
        description = "Whether the chosen font is a NerdFont.";
      };
    };

    tty = {
      size = mkOption {
        type = types.enum [
          "12"
          "14"
          "16"
          "18"
          "20"
          "22"
          "24"
          "28"
          "32"
        ];
        default = if config.dro1dSystems.system.isPortable then "24" else "20";
        defaultText = lib.literalExpression "if config.dro1dSystems.system.isPortable then \"24\" else \"20\"";
        description = "Font size.";
      };

      bold = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to bold the tty font.";
      };
    };

    extraFontPackages = mkOption {
      type = with types; listOf package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.corefonts ]";
      description = "A list of extra fonts.packages to install.";
    };
  };

  config = {
    fonts = {
      fontconfig.enable = true;

      enableDefaultPackages = true;

      packages = lib.unique (
        [
          cfg.default.package
          cfg.terminal.package
        ]
        ++ cfg.extraFontPackages
      );
    };

    console = {
      earlySetup = true;
      packages = [ pkgs.terminus_font ];
      font = "ter-1${cfg.tty.size}${if cfg.tty.bold then "b" else "n"}";
    };

    # home-manager.users = mapAttrs (_username: _u: {
    # }) users;
  };
}
