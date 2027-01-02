{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs;

  cfg = config.dro1dSystems.applications.xplr;
  users = config.dro1dSystems.system.users.users;

  # TODO: Hard dependency on kitty - get a defaultTerminal option at some point
  xplr-picker = pkgs.writeShellScriptBin "xplr-picker" ''
    # Arguments from xdg-desktop-portal-termfilechooser
    MULTIPLE=$1
    DIRECTORY=$2
    SAVE_MODE=$3
    SAVE_PATH=$4
    OUT_PATH=$5

    TERM_BIN="${pkgs.kitty}/bin/kitty"
    XPLR_BIN="${pkgs.xplr}/bin/xplr"

    # 1. Build the xplr command based on inputs
    XPLR_ARGS=""

    # If directory mode is requested
    if [ "$DIRECTORY" -eq 1 ]; then
        XPLR_ARGS="$XPLR_ARGS --print-pwd-as-result"
    fi

    # If saving a file, we might want to start at the suggested path's directory
    if [ "$SAVE_MODE" -eq 1 ] && [ -n "$SAVE_PATH" ]; then
        if [[ -d "$SAVE_PATH" ]]; then
          START_DIR="$SAVE_PATH"
        else
          START_DIR=$(dirname "$SAVE_PATH")
        fi
        XPLR_ARGS="$START_DIR $XPLR_ARGS"
    fi

    # 2. Launch the terminal and xplr
    # We use --force-focus to ensure the selection is sent to stdout
    # The output is redirected to the path provided by the portal (OUT_PATH)

    $TERM_BIN --class "xplr-picker" -e sh -c "$XPLR_BIN $XPLR_ARGS > \"$OUT_PATH\""

    # 3. Handle 'Save' specifics
    # If in save mode and xplr returned nothing (or just a directory),
    # the portal might need the full path including the filename.
    # Most users prefer to just 'touch' the file in xplr or select the folder.
  '';
in
{
  config = mkIf cfg.isDefaultFileChooser {
    environment.systemPackages = with pkgs; [
      xdg-desktop-portal-termfilechooser
    ];

    home-manager.users = mapAttrs (_username: _u: {
      home.packages = [ xplr-picker ];

      xdg.portal = {
        # ensure enabled
        enable = true;

        extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];

        config.common = {
          "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
        };
      };

      home.file.".config/xdg-desktop-portal-termfilechooser/config".text = ''
        [filechooser]
        cmd=${xplr-picker}/bin/xplr-picker
      '';

    }) users;
  };
}
