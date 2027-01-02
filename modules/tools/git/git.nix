{
  self,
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
    mapAttrs
    mkEnableOption
    concatMapStringsSep
    filter
    attrValues
    optionals
    ;
  inherit (config.nix-styles) colors;
  inherit (config.dro1dSystems.desktop) fonts;

  cfg = config.dro1dSystems.tools.git;
  users = config.dro1dSystems.system.users.users;

  allowedSigners = pkgs.writeText "allowed_signers" (
    concatMapStringsSep "\n" (
      u: concatMapStringsSep "\n" (key: "${u.identity.email} ${key}") u.identity.pubKeys
    ) (filter (u: u.identity.pubKeys != [ ]) (attrValues users))
  );

in
{
  options.dro1dSystems.tools.git = {
    enable = mkEnableOption "Enable git.";

    defaultBranch = mkOption {
      type = types.str;
      default = "master";
      description = "Name of the default branch.";
    };

    defaultPullRebase = mkOption {
      type = types.bool;
      default = true;
      description = "Whether git should rebase by default on pull.";
    };

    signByDefault = mkOption {
      type = types.bool;
      default = true;
      description = "Whether git should sign commits by default.";
    };

    tui = {
      lazygit = {
        enable = mkEnableOption "Enable LazyGit - Git TUI.";
      };
    };

    cli = {
      github = {
        enable = mkEnableOption "Enable the official GitHub CLI.";
      };
    };
  };

  config = mkIf cfg.enable {
    environment = {
      systemPackages = [
        pkgs.git
        pkgs.git-filter-repo

        (pkgs.writeScriptBin "git-dl" (builtins.readFile (self + /utils/git-dl.sh)))
      ]
      ++ optionals cfg.cli.github.enable [ pkgs.gh ]
      ++ optionals cfg.tui.lazygit.enable [ pkgs.lazygit ];

      shellAliases = {
        lg = mkIf cfg.tui.lazygit.enable "lazygit";
      };
    };

    programs.git = {
      enable = true;
      lfs.enable = true;
    };

    home-manager.users = mapAttrs (_username: u: {
      programs = {
        diff-so-fancy = {
          enable = true;
          enableGitIntegration = true;
        };

        git = {
          enable = true;
          lfs.enable = true;

          signing = {
            format = "ssh";
            key = "~/.ssh/id_ed25519.pub";
            signByDefault = cfg.signByDefault;
          };

          settings = {
            user = {
              name = u.identity.name;
              email = u.identity.email;
            };

            core.sshCommand = "ssh -i ~/.ssh/id_ed25519";
            gpg.ssh.allowedSignersFile = "${allowedSigners}";

            init.defaultBranch = cfg.defaultBranch;
            push.autoSetupRemote = true;
            pull.rebase = cfg.defaultPullRebase;

            alias = {
              br = "branch";
              co = "checkout";
              st = "status";
              ls = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate";
              ll = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate --numstat";
              lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
              cm = "!sh -c 'if [ \"$(git diff --cached --name-only)\" = \"flake.lock\" ]; then git commit --no-edit; else git commit \"$@\"; fi' -";
              ca = "commit -am";
              dc = "diff --cached";
              amend = "commit --amend -m";

              # aliases for submodule
              update = "submodule update --init --recursive";
              foreach = "submodule foreach";

              # big bois
              stage-lines = ''!f() { [ -z "$1" ] && echo "Usage: git stage-lines <regex> [pathspec...]" >&2 && return 1; pat="$1"; shift; git diff -U0 -- "$@" | awk -v pat="$pat" '/^diff --git/ { header = $0; printed_header = 0; next } /^(index|---|\+\+\+)/ { header = header "\n" $0; next } /^@@/ { match($0, /\+([0-9]+)/, m); new_line = m[1]; next } /^\+/ { if (substr($0, 2) ~ pat) { if (!printed_header) { print header; printed_header = 1 }; print "@@ -" new_line ",0 +" new_line ",1 @@"; print $0 }; new_line++; next } /^-/ { if (substr($0, 2) ~ pat) { if (!printed_header) { print header; printed_header = 1 }; print "@@ -" new_line ",1 +" new_line ",0 @@"; print $0 }; next }' | git apply --cached --unidiff-zero --allow-empty; }; f'';
              unstage-lines = ''!f() { [ -z "$1" ] && echo "Usage: git unstage-lines <regex> [pathspec...]" >&2 && return 1; pat="$1"; shift; git diff --cached -U0 -- "$@" | awk -v pat="$pat" '/^diff --git/ { header = $0; printed_header = 0; next } /^(index|---|\+\+\+)/ { header = header "\n" $0; next } /^@@/ { match($0, /\+([0-9]+)/, m); new_line = m[1]; next } /^\+/ { if (substr($0, 2) ~ pat) { if (!printed_header) { print header; printed_header = 1 }; print "@@ -" new_line ",0 +" new_line ",1 @@"; print $0 }; new_line++; next } /^-/ { if (substr($0, 2) ~ pat) { if (!printed_header) { print header; printed_header = 1 }; print "@@ -" new_line ",1 +" new_line ",0 @@"; print $0 }; next }' | git apply --cached --reverse --unidiff-zero --allow-empty; }; f'';
            };
          };

          ignores = [
            ".classpath"
            "*.env"
            ".flattened-pom.xml"
            ".gradle/"
            ".idea/"
            "*.iml"
            "*.settings"
            "*.tgz"
            "tmux-*.log"
            "bin/"
            "build/"
            "out/"
            "result/"
            "result"
            "target/"
            "__pycache__"
            "**/.DS_Store"
          ];
        };

        lazygit = {
          enable = cfg.tui.lazygit.enable;

          settings = {
            git = {
              overrideGpg = true; # allow rename via interactive rebase
              branchLogCmd = "git log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit {{branchName}} --";
            };

            customCommands = [
              {
                key = "c"; # override builtin popup in favour of using editor
                context = "files";
                description = "Auto-commit flake.lock or commit in $EDITOR";
                command = ''
                  if [ "$(git diff --cached --name-only)" = "flake.lock" ]; then
                    git commit --no-edit
                  else
                    git commit
                  fi
                '';
                output = "terminal";
              }
            ];

            gui = {
              paging.pager = "diff-so-fancy";

              expandFocusedSidePanel = true;
              expandedSidePanelWeight = 3;

              nerdFontsVersion = if fonts.terminal.isNerdFont then "3" else "";
              showIcons = fonts.terminal.isNerdFont;
              showFileIcons = fonts.terminal.isNerdFont;

              theme = {
                lightTheme = !config.nix-styles.isDark;

                activeBorderColor = [
                  "'${colors.hex.color10}'"
                  "bold"
                ];

                inactiveBorderColor = [ "'${colors.hex.inactive-tab-background}'" ];

                searchingActiveBorderColor = [
                  "${colors.hex.color6}"
                  "bold"
                ];

                optionsTextColor = [ "${colors.hex.color4}" ];

                selectedLineBgColor = [ "${colors.hex.selection-background}" ];

                inactiveViewSelectedLineBgColor = [ "bold" ];

                cherryPickedCommitFgColor = [ "${colors.hex.background}" ];

                cherryPickedCommitBgColor = [ "${colors.hex.color6}" ];

                markedBaseCommitFgColor = [ "${colors.hex.background}" ];

                markedBaseCommitBgColor = [ "${colors.hex.color3}" ];

                unstagedChangesColor = [ "${colors.hex.color1}" ];

                defaultFgColor = [ "${colors.hex.foreground}" ];
              };
            };
          };
        };
      };
    }) users;
  };
}
