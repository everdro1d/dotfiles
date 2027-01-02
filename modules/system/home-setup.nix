{ config, lib, ... }:
let
  inherit (lib)
    mkIf
    types
    mkOption
    mkEnableOption
    mapAttrs
    ;
  cfg = config.dro1dSystems.home.setup;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.home.setup = {
    enable = mkEnableOption "Enable default home directory setup.";

    useStandardNames = mkOption {
      type = types.bool;
      default = false;
      description = "i.e: `~/Downloads` instead of `~/download`";
    };
  };

  config =
    let
      downloadsDir = if cfg.useStandardNames then "$HOME/Downloads" else "$HOME/download";
      documentsDir = if cfg.useStandardNames then "$HOME/Documents" else "$HOME/docs";
      picturesDir  = if cfg.useStandardNames then "$HOME/Pictures" else "$HOME/media/images";
      musicDir     = if cfg.useStandardNames then "$HOME/Music" else "$HOME/media/music";
      videosDir    = if cfg.useStandardNames then "$HOME/Videos" else "$HOME/media/videos";

      projectsDir  = if cfg.useStandardNames then "$HOME/Projects" else "$HOME/project";
      gamesDir     = if cfg.useStandardNames then "$HOME/Games" else "$HOME/games";
      cloudDir     = if cfg.useStandardNames then "$HOME/Cloud" else "$HOME/cloud";
    in
    mkIf cfg.enable {

      home-manager.users = mapAttrs (_username: _u: { lib, ... }: {
        home = {
          sessionVariables = {
            PROJECTS = "${projectsDir}";
          };

          # link files (in store)
          file = {
            # "something.smth".source = ./something.smth;
          };

          # create/link files & directories
          activation = {
            createDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
              dirs=(
                "${cloudDir}"
                "${cloudDir}/server"
                "${cloudDir}/server/images"
                "${cloudDir}/server/swap"

                "${downloadsDir}"
                "${documentsDir}"
                "${projectsDir}"
                "${gamesDir}"

                ${lib.optionalString (!cfg.useStandardNames) "$HOME/media"}
                "${picturesDir}"
                "${picturesDir}/screenshots"
                "${picturesDir}/wallpapers"

                "${musicDir}"
                "${videosDir}"
              )

              for dir in "''${dirs[@]}"; do
                [[ -d "$dir" ]] || run mkdir -p "$dir"
              done
            '';

            linkDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
              run ln -sfn $VERBOSE_ARG \
                  ${cloudDir}/server/images \
                  ${picturesDir}/cloud

              run ln -sfn $VERBOSE_ARG \
                  ${cloudDir}/server/images/Wallpapers/*/ \
                  ${picturesDir}/wallpapers/
            '';
          };
        };
      }) users;
    };
}
