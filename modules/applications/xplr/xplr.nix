{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    mkEnableOption
    mapAttrs
    types
    optionalAttrs
    optionalString
    ;

  cfg = config.dro1dSystems.applications.xplr;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.xplr = {
    enable = mkEnableOption "Enable and setup xplr";

    isDefaultFileChooser = mkOption {
      type = types.bool;
      default = false;
      description = "Use xplr as the default file chooser";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      xplr
    ];

    home-manager.users = mapAttrs (_username: _u: {
      programs.xplr = {
        enable = true;

        plugins = {
          regex-search = pkgs.fetchFromGitHub {
            owner = "sayanarijit";
            repo = "regex-search.xplr";
            rev = "a0273d384deb8c774104dd0f636927cd35b45f30";
            hash = "sha256-HwW9q6bt4+YmmIaqFKy9PGqePv5MepThmqWzZW2FpI4=";
          };

          map = pkgs.fetchFromGitHub {
            owner = "sayanarijit";
            repo = "map.xplr";
            rev = "ed774d21195246060ae2d9cae83f82c698e9d8e7";
            hash = "sha256-ZOxkl0ipAQe/kZlgymTRGTd9rtLBHasL3lp97bypsig=";
          };

          context-switch = pkgs.fetchFromGitHub {
            owner = "igorepst";
            repo = "context-switch.xplr";
            rev = "85ac284b33144540741f48a5a42d3366d00acae9";
            hash = "sha256-ryVvZIMBkG7FpJVpEj0SfibWFDEEsvA8089ptErlqwg=";
          };

          zentable = pkgs.fetchFromGitHub {
            owner = "sayanarijit";
            repo = "zentable.xplr";
            rev = "6e247bc75fc97a0b80290ae4ce4301241e298c4f";
            hash = "sha256-iomaBYc3Bj/JIGIGzjcKOyZXUmZedCPvDkC1cyyrhQo=";
          };

        }
        // optionalAttrs config.dro1dSystems.desktop.isWayland {
          wl-clipboard = pkgs.fetchFromGitHub {
            owner = "sayanarijit";
            repo = "wl-clipboard.xplr";
            rev = "a3ffc87460c5c7f560bffea689487ae14b36d9c3";
            hash = "sha256-I4rh5Zks9hiXozBiPDuRdHwW5I7ppzEpQNtirY0Lcks=";
          };
        }
        // optionalAttrs config.dro1dSystems.tools.fzf.enable {
          fzf = pkgs.fetchFromGitHub {
            owner = "sayanarijit";
            repo = "fzf.xplr";
            rev = "c8991f92946a7c8177d7f82ed939d845746ebaf5";
            hash = "sha256-dpnta67p3fYEO3/GdvFlqzdyiMaJ9WbsnNmoIRHweMI=";
          };
        };

        extraConfig = ''
          ${optionalString config.dro1dSystems.desktop.isWayland ''
            require("wl-clipboard").setup {
              copy_command = "wl-copy -t text/uri-list",
              paste_command = "wl-paste",
              keep_selection = true,
            }
          ''}

          ${optionalString config.dro1dSystems.tools.fzf.enable ''
            require("fzf").setup {
              mode = "default",
              key = "ctrl-f",
              bin = "fzf",
              args = "--preview 'pistol {}'",
              recursive = true,
              enter_dir = true,
            }
          ''}

          require("regex-search").setup {
            mode = "default",
            key = "/",
            prompt = "/",
            initial_input = "(?i)^",
          }

          require("context-switch").setup()

          require("zentable").setup()

          xplr.fn.custom.preview_pane = {}
          xplr.fn.custom.preview_pane.render = function(ctx)
            local n = ctx.app.focused_node
            if n then
              local fallback = xplr.util.to_yaml(xplr.util.node(n.relative_path))
              if n.is_dir then
                return {
                  CustomOutput = {
                    ui = { title = { format = " dir " } },
                    command = { "tree", "-x", "-C", "-L", "2", n.relative_path },
                    fallback = fallback,
                  },
                }
              elseif n.mime_essence and n.mime_essence:match("^image/") then
                return {
                  CustomGraphics = {
                    ui = { title = { format = " img " .. n.relative_path .. " " } },
                    path = n.relative_path,
                    fallback = fallback,
                  },
                }
              elseif n.is_file then
                return {
                  CustomOutput = {
                    ui = { title = { format = " file " } },
                    command = {
                      "bat",
                      "-f",
                      "--binary=as-text",
                      string.format("--line-range=:%s", ctx.layout_size.height),
                      string.format("--terminal-width=%s", ctx.layout_size.width),
                      n.relative_path,
                    },
                    fallback = fallback,
                  },
                }
              else
                return {
                  CustomParagraph = { ui = { title = { format = " unknown " } }, body = fallback },
                }
              end
            end
            return { CustomParagraph = { ui = { title = { format = " err " } }, body = "" } }
          end

          local preview_pane = { Dynamic = "custom.preview_pane.render" }

          xplr.config.layouts.builtin.default =
            xplr.util.layout_replace(xplr.config.layouts.builtin.default, "HelpMenu", preview_pane)
        '';
      };
    }) users;
  };
}
