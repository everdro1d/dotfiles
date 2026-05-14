{ self, config, inputs, pkgs, ... }:
let
  inherit (config.nix-styles) colors;
in
{
  programs.anyrun = {
    enable = true;
    config = {
      x = { fraction = 0.5; };
      y = { fraction = 0.25; };
      width = { fraction = 0.6; };
      height = { fraction = 0.06; };

      hideIcons = false;
      hidePluginInfo = true;

      ignoreExclusiveZones = false;
      layer = "overlay";
      closeOnClick = true;

      showResultsImmediately = false;
      maxEntries = 10;

      plugins = [
        "${pkgs.anyrun}/lib/libapplications.so"
        "${pkgs.anyrun}/lib/libwebsearch.so"
        #"${pkgs.anyrun}/lib/libsymbols.so"
        "${pkgs.anyrun}/lib/libshell.so"
        "${pkgs.anyrun}/lib/libnix_run.so"

        "${inputs.dro1d-anyrun-plugins.packages.${pkgs.stdenv.hostPlatform.system}.bookmarks-launcher}/lib/libbookmarks_launcher.so"
        "${inputs.dro1d-anyrun-plugins.packages.${pkgs.stdenv.hostPlatform.system}.tmuxinator-launcher}/lib/libtmuxinator_launcher.so"
      ];
    };

    extraCss = ''
      @define-color accent ${colors.hex.color5};
      @define-color bg-color rgba(${colors.inner.rgb.background},0.95);
      @define-color fg-color ${colors.hex.foreground};
      @define-color desc-color rgba(${colors.inner.rgb.foreground},0.8);

      ${builtins.readFile (self + /home-manager/raw/apps/anyrun.css)}
    '';

    extraConfigFiles."applications.ron".text = ''
      Config(
        desktop_actions: false,

        max_entries: 5,

        hide_description: true,

        // A command to preprocess the command from the desktop file. The commands should take arguments in this order:
        // command_name <term|no-term> <command>
        // preprocess_exec_script: Some("/home/user/.local/share/anyrun/preprocess_application_command.sh")

        terminal: Some(Terminal(
          command: "kitty",
          args: "{}",
        )),
      )
    '';

    extraConfigFiles."websearch.ron".text = ''
      Config(
        prefix: "?",
        engines: [
          Google,
          Custom(
            name: "nixpkgs-unstable",
            url: "search.nixos.org/packages?channel=unstable&query={}"
          )
        ]
      )
    '';

    extraConfigFiles."shell.ron".text = ''
      Config(
        prefix: ":sh",
        shell: bash,
      )
    '';

    extraConfigFiles."nix-run.ron".text = ''
      Config(
        prefix: ":nr",
        allow_unfree: true,
        channel: "nixpkgs-unstable",
        max_entries: 3,
      )
    '';

    extraConfigFiles."bookmarks-launcher.ron".text = ''
      Config(
        prefix: ":b",
        max_entries: 10,

        bookmarks_file: "~/.config/qutebrowser/bookmarks/urls"
      )
    '';

    extraConfigFiles."tmuxinator-launcher.ron".text = ''
      Config(
        prefix: ":t",
        max_entries: 10,

        directories: [
          (
            path: "$PROJECTS",
            depth: 1,
          ),
          (
            path: "$NIX_DOTFILES",
            depth: 0,
          ),
        ],
      )
    '';
  };
}
