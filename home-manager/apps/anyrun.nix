{ pkgs, ... }:

{
  programs.anyrun = {
    enable = true;
    config = {
      x = { fraction = 0.5; };
      y = { fraction = 0.3; };
      width = { fraction = 0.7; };
      height = { fraction = 0.1; };

      hideIcons = false;
      hidePluginInfo = true;

      ignoreExclusiveZones = false;
      layer = "overlay";
      closeOnClick = true;

      showResultsImmediately = false;
      maxEntries = null;

      plugins = [
        "${pkgs.anyrun}/lib/libapplications.so"
        "${pkgs.anyrun}/lib/libwebsearch.so"
        #"${pkgs.anyrun}/lib/libsymbols.so"
        "${pkgs.anyrun}/lib/libshell.so"
        "${pkgs.anyrun}/lib/libnix_run.so"
      ];
    };

    extraCss = builtins.readFile ./../raw/apps/anyrun.css;

    extraConfigFiles."applications.ron".text = ''
      Config(
        desktop_actions: true,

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
        prefix: ":nr ",
        allow_unfree: true,
        channel: "nixpkgs-unstable",
        max_entries: 3,
      )
    '';

  };
}
