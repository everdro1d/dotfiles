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

          template() {
            if [ $# -lt 2 ]; then
              echo "Usage: template <init|new> <template-name> [extra-args...]" >&2
              return 1
            fi

            local subcmd="$1"
            local tmpl="$2"
            shift 2

            nix flake "$subcmd" -t "''${FLAKE}#''${tmpl}" "$@"
          }

          _template_completions() {
            local cur="''${COMP_WORDS[COMP_CWORD]}"

            if [[ $COMP_CWORD -eq 1 ]]; then
              COMPREPLY=($(compgen -W "init new" -- "$cur"))
            elif [[ $COMP_CWORD -eq 2 ]]; then
              if [[ -n "$FLAKE" ]]; then
                local templates
                templates=$(nix eval --raw "''${FLAKE}#templates" --apply 't: builtins.concatStringsSep " " (builtins.attrNames t)' 2>/dev/null)
                COMPREPLY=($(compgen -W "$templates" -- "$cur"))
              fi
            else
              # Fall back to standard file/directory completion for 3rd+ arguments
              COMPREPLY=($(compgen -f -- "$cur"))
            fi
          }

          complete -o filenames -F _template_completions template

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

          template() {
            if [ $# -lt 2 ]; then
              echo "Usage: template <init|new> <template-name> [extra-args...]" >&2
              return 1
            fi

            local subcmd="$1"
            local tmpl="$2"
            shift 2

            nix flake "$subcmd" -t "''${FLAKE}#''${tmpl}" "$@"
          }

          _template() {
            local -a subcmds templates

            if (( CURRENT == 2 )); then
              subcmds=(
                'init:Initialize a template in the current directory'
                'new:Create a new directory from a template'
              )
              _describe 'subcommand' subcmds
            elif (( CURRENT == 3 )); then
              if [[ -n "$FLAKE" ]]; then
                # Query template attribute names from $FLAKE via nix eval
                templates=(''${(f)"$(nix eval --raw "''${FLAKE}#templates" --apply 't: builtins.concatStringsSep "\n" (builtins.attrNames t)' 2>/dev/null)"})
                _describe 'template' templates
              fi
            else
              _files
            fi
          }

          compdef _template template

          ${optionalString config.dro1dSystems.tools.fzf.enable "source <(fzf --zsh)"}
        '';
      };

      fish = mkIf (cfg.defaultShell == "fish") {
        enable = true;
        interactiveShellInit = ''
          set -g fish_greeting ""
          fish_vi_key_bindings

          bind \ee edit_command_buffer

          function template --description "Initialize or create a project from a flake template"
              if test (count $argv) -lt 2
                  echo "Usage: template <init|new> <template-name> [extra-args...]" >&2
                  return 1
              end

              set -l subcmd $argv[1]
              set -l tmpl $argv[2]

              nix flake $subcmd -t "$FLAKE#$tmpl" $argv[3..-1]
          end

          # Helper to fetch template names from $FLAKE
          function __fish_flake_templates
              if set -q FLAKE; and test -n "$FLAKE"
                  nix eval --raw "$FLAKE#templates" --apply 't: builtins.concatStringsSep "\n" (builtins.attrNames t)' 2>/dev/null
              end
          end

          # Disable default file completions unless on the 3rd+ argument
          complete -c template -f

          # 1st argument: subcommands
          complete -c template -n "test (count (commandline -opc)) -eq 1" -a "init" -d "Initialize in current directory"
          complete -c template -n "test (count (commandline -opc)) -eq 1" -a "new" -d "Create a new directory"

          # 2nd argument: dynamic templates from $FLAKE
          complete -c template -n "test (count (commandline -opc)) -eq 2" -a "(__fish_flake_templates)" -d "Flake template"

          # 3rd+ arguments: restore file/directory completion (useful for `template new <tmpl> <dir>`)
          complete -c template -n "test (count (commandline -opc)) -ge 3" -F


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
