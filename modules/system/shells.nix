{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    types
    mkOption
    mkEnableOption
    optionals
    optionalString
    ;
  cfg = config.dro1dSystems.system.shells;
in
{
  options.dro1dSystems.system.shells = {
    enable = mkEnableOption "Enable default shell configurations.";

    defaultShell = mkOption {
      type = types.enum [
        "bash"
        "zsh"
        "fish"
      ];
      default = "bash";
      description = "Set default shell for all users.";
    };

    historyControl = mkOption {
      type = types.str;
      default = "ignoreboth";
      description = "Value for HISTCONTROL (and zsh equivalents) variable (e.g., ignorespace, ignoredups, ignoreboth).";
    };

    historySize = mkOption {
      type = types.int;
      default = 10000;
      description = "Number of history lines to retain.";
    };
  };

  config = mkIf cfg.enable {

    users.defaultUserShell = pkgs."${cfg.defaultShell}";

    programs = {
      bash = mkIf (cfg.defaultShell == "bash") {
        enable = true;
        completion.enable = true;

        interactiveShellInit = ''
          export HISTCONTROL="${cfg.historyControl}"
          export HISTSIZE=${toString cfg.historySize}
          export HISTFILESIZE=${toString (cfg.historySize * 2)}

          bind '"\ee": edit-and-execute-command'

          shopt -s histappend checkwinsize globstar cdspell cmdhist

          mkcd() {
            mkdir -p -- "$1" && cd -- "$1"
          }

          ${optionalString config.dro1dSystems.tools.fzf.enable ''eval "$(fzf --bash)"''}
        '';
      };

      zsh = mkIf (cfg.defaultShell == "zsh") {
        enable = true;
        enableCompletion = true;

        setOptions = [
          "HIST_REDUCE_BLANKS"
          "HIST_EXPIRE_DUPS_FIRST"
          "SHARE_HISTORY"
          "AUTO_CD"
          "EXTENDED_GLOB"
        ]
        ++ optionals (cfg.historyControl == "ignoreboth" || cfg.historyControl == "ignoredups") [
          "HIST_IGNORE_DUPS"
        ]
        ++ optionals (cfg.historyControl == "ignoreboth" || cfg.historyControl == "ignorespace") [
          "HIST_IGNORE_SPACE"
        ];

        interactiveShellInit = ''
          export HISTSIZE=${toString cfg.historySize}
          export SAVEHIST=${toString (cfg.historySize * 2)}
          export KEYTIMEOUT=1

          autoload -Uz edit-command-line
          zle -N edit-command-line
          bindkey '\ee' edit-command-line

          mkcd() {
            mkdir -p -- "$1" && cd -- "$1"
          }

          ${optionalString config.dro1dSystems.tools.fzf.enable "source <(fzf --zsh)"}
        '';
      };

      fish = mkIf (cfg.defaultShell == "fish") {
        enable = true;
        interactiveShellInit = ''
          set -g fish_greeting ""
          fish_vi_key_bindings

          bind \ee edit_command_buffer

          ${optionalString config.dro1dSystems.tools.fzf.enable "fzf --fish | source"}
        '';

        shellFunctions = {
          mkcd = {
            body = "mkdir -p -- $argv[1]; and cd -- $argv[1]";
          };
        };
      };
    };

    environment = {
      sessionVariables = {
        BLOCKSIZE = "human";
        LESS = "-R --mouse -F -X";
      };

      shellAliases = {
        ".."  = "cd ..";
        "..." = "cd ../..";
        "l"   = "ls -lah";
        "la"  = "ls -A";
        "ll"  = "ls -l";
      };
    };
  };
}
