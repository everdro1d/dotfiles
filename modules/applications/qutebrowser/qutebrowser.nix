{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkMerge
    mapAttrs
    optionalString
    ;
  inherit (config.nix-styles) colors;

  TAILSCALE_NAME = "axolotl-beardie";
  LINKDING_URL = "https://linkding.${TAILSCALE_NAME}.ts.net";

  # enable qutebrowser pdfjs if pdfcraft is not enabled
  enablePDF = !config.dro1dSystems.applications.artcraft.pdfcraft.enable;

  cfg = config.dro1dSystems.applications.qutebrowser;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.qutebrowser.enable =
    mkEnableOption "Enable and setup qutebrowser";

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      qutebrowser
    ];

    xdg.mime.defaultApplications = mkIf enablePDF {
      "application/pdf" = "org.qutebrowser.qutebrowser.desktop";
    };

    home-manager = {
      sharedModules = [
        inputs.browserStartpage.homeManagerModules.default
      ];

      users = mapAttrs (username: _u: { lib, ... }: {
        browserStartpage.browserName = "qutebrowser";

        home = {
          # define base urls in dotfiles and copy to each user if the files dont yet exist
          activation.linkFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            QUTE_DIR="$HOME/.config/qutebrowser"
            # ensure exists
            run mkdir -p "$QUTE_DIR/bookmarks"

            if [ ! -f "$QUTE_DIR/bookmarks/urls" ]; then
              run cp ${./bookmarks/urls} "$QUTE_DIR/bookmarks/urls"
              run chmod 644 "$QUTE_DIR/bookmarks/urls"
            fi

            if [ ! -f "$QUTE_DIR/quickmarks" ]; then
              run cp ${./quickmarks} "$QUTE_DIR/quickmarks"
              run chmod 644 "$QUTE_DIR/quickmarks"
            fi
          '';

          file = {
            ".config/qutebrowser/userscripts/open-proton-pass" = {
              text = builtins.readFile ./scripts/open-proton-pass.sh;
              executable = true;
            };

            ".config/qutebrowser/userscripts/translate" = {
              text = builtins.readFile ./scripts/translate.sh;
              executable = true;
            };

            ".config/qutebrowser/userscripts/linkding" = {
              text = builtins.readFile ./scripts/linkding.sh;
              executable = true;
            };

            ".config/qutebrowser/help.html" = {
              text = builtins.readFile ./help.html;
            };
          };
        };

        programs.qutebrowser = {
          enable = true;

          aliases = {
            "w" = "session-save";
            "q" = "close";
            "qa" = "quit";
            "wq" = "quit --save";
          };

          keyBindings = {
            normal = {
              "<F1>" = mkMerge [
                "config-cycle tabs.show never multiple"
                "config-cycle statusbar.show in-mode always"
                "config-cycle scrolling.bar never always"
              ];

              "pt" = "open -t -- {clipboard}";
              "E" = "edit-url";

              # dvorak remaps
              # h still works
              "t" = "scroll down";
              "T" = "tab-prev";
              "J" = "tab-prev"; # qwerty

              "n" = "scroll up";
              "N" = "tab-next";
              "K" = "tab-next"; # qwerty

              "s" = "scroll right";
              "S" = "forward";

              "u" = "hint";
              "U" = "hint all tab";

              "yu" = "hint links yank"; # ;y by default

              ",t" = "hint userscript link translate";
              ",T" = "hint userscript all translate --text";

              "<Ctrl+t>" = "spawn --userscript translate";
              "<Ctrl+Shift+T>" = "spawn --userscript translate --tab";

              "<Space>u" = "undo";
              "<Space>U" = "undo -w";

              "<Space>vq" = "bookmark-list --tab"; # quickmarks
              "<Space>vb" = "open -t ${LINKDING_URL}"; # view linkding page
              "<Space>vlb" = "bookmark-list --tab --jump"; # view local bookmarks
              "<Space>vh" = "history --tab";
              "<Space>vs" = "view-source";

              "<Space>sf" = "save";
              "<Space>sl" = "cmd-set-text -s :set -t";
              "<Space>ss" = "cmd-set-text -s :set";

              "b" = null;
              "B" = null;

              "baa" = "spawn --userscript linkding ${LINKDING_URL}"; # add a bookmark to linkding
              "bs" = "cmd-set-text :open -t ${LINKDING_URL}?q="; # search linkding bookmarks for the given text

              "bal" = "cmd-set-text :bookmark-add {url} \"[";
              "baL" = "bookmark-add {url} {title}";

              "bdl" = "bookmark-del {url}";
              "bDl" = "bookmark-del {url:domain}";

              "br" = "bookmarks-reload"; # reload local bookmarks

              "aa" = "quickmark-save";

              "m" = "search-next";
              "M" = "search-prev";

              ",po" = "spawn --userscript open-proton-pass";

              ",au" = "adblock-update";
            };

            caret = {
              # dvorak
              # h still same
              "t" = "move-to-next-line";
              "T" = "scroll down";

              "n" = "move-to-prev-line";
              "N" = "scroll up";

              "s" = "move-to-next-char";
              "S" = "scroll right";

              "^" = "move-to-start-of-line";
            };

            insert = { };

            passthrough = {
              "<Alt-o>" = "cmd-set-text -s :open";
              "<Alt-O>" = "cmd-set-text -s :open -t";
              "<Alt-/>" = "cmd-set-text /";
              "<Alt-:>" = "cmd-set-text :";
            };
          };

          settings = {
            content = {
              autoplay = false;
              pdfjs = enablePDF;

              #permissions
              desktop_capture = "ask";
              geolocation = "ask";
              mouse_lock = "ask";
              persistent_storage = "ask";

              media = {
                audio_capture = "ask";
                audio_video_capture = "ask";
                video_capture = "ask";
              };

              javascript = {
                enabled = true;
                clipboard = "ask";
              };

              notifications = {
                enabled = "ask";
                presenter = "auto";
                show_origin = true;
              };
              #---

              blocking = {
                enabled = true;
                method = "adblock";

                adblock.lists = [
                  "https://easylist.to/easylist/easylist.txt"
                  "https://easylist.to/easylist/easyprivacy.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/legacy.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-general.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-mobile.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2020.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2021.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2022.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2023.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2024.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2025.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2026.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2027.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badware.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/privacy.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/privacy-removeparam.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badlists.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances-cookies.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances-others.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badlists.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/quick-fixes.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/resource-abuse.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/unbreak.txt"
                  "https://github.com/uBlockOrigin/uAssets/raw/master/filters/lan-block.txt"
                ];

                whitelist = [ ];
              };

              headers = {
                do_not_track = true;
                # tmp disable UA override due to cloudflare blocking
                # Use firefox UA due to failure to sign into google services
                # - Global as google checks UA from multiple sources
                # user_agent = "Mozilla/5.0 ({os_info}; rv:162.0) Gecko/20100101 Firefox/162.0";
              };
            };

            messages.timeout = 5000;

            tabs = {
              show = "multiple";
              indicator.width = 2;
              select_on_remove = "last-used";
              mode_on_change = "restore";
            };

            hints = {
              border = "1px solid ${colors.hex.foreground}";
              # dvorak
              chars = "aoeuidhtns";
            };

            zoom.default = if config.dro1dSystems.system.isPortable then "90%" else "115%";

            completion = {
              scrollbar.width = 10;
              web_history.max_items = 10;

              open_categories = [
                "searchengines"
                "quickmarks"
                "bookmarks"
                "history"
                "filesystem"
              ];
            };

            confirm_quit = [
              "multiple-tabs"
              "downloads"
            ];

            # download dir, editor cmd, and file explorer moved to extraConfig

            input.insert_mode.auto_load = true;

            # --- colors ---
            colors = {
              statusbar = {
                normal = {
                  fg = colors.hex.foreground;
                  bg = colors.hex.background;
                };

                insert = {
                  fg = colors.hex.background;
                  bg = colors.hex.color10;
                };

                command = {
                  fg = colors.hex.background;
                  bg = colors.hex.color3;
                };

                caret = {
                  fg = colors.hex.background;
                  bg = colors.hex.color4;

                  selection = {
                    fg = colors.hex.selection-foreground;
                    bg = colors.hex.selection-background;
                  };
                };

                passthrough = {
                  fg = if config.nix-styles.isDark then colors.hex.foreground else colors.hex.background;
                  bg = colors.hex.color1;
                };

                url = {
                  fg = colors.hex.url-color;

                  error.fg = colors.hex.color1;
                  warn.fg = colors.hex.color16;
                  success.http.fg = colors.hex.color16;
                  success.https.fg = colors.hex.color10;
                  hover.fg = colors.hex.color4;
                };
              };

              tooltip = {
                fg = colors.hex.foreground;
                bg = colors.hex.background;
              };

              webpage = {
                bg = colors.hex.background;

                darkmode = {
                  enabled = config.nix-styles.isDark;

                  algorithm = "lightness-cielab";
                  policy = {
                    images = "never";
                  };
                };

                preferred_color_scheme = if config.nix-styles.isDark then "dark" else "light";
              };

              tabs = {
                bar.bg = colors.hex.background;
                even = {
                  fg =
                    if config.nix-styles.isDark then
                      colors.hex.inactive-tab-foreground
                    else
                      colors.hex.active-tab-foreground;
                  bg = colors.hex.inactive-tab-background;
                };
                odd = {
                  fg =
                    if config.nix-styles.isDark then
                      colors.hex.inactive-tab-foreground
                    else
                      colors.hex.active-tab-foreground;
                  bg = colors.hex.inactive-tab-background;
                };

                selected = {
                  even = {
                    fg = if config.nix-styles.isDark then colors.hex.active-tab-foreground else colors.hex.color4;
                    bg = colors.hex.active-tab-background;
                  };
                  odd = {
                    fg = if config.nix-styles.isDark then colors.hex.active-tab-foreground else colors.hex.color4;
                    bg = colors.hex.active-tab-background;
                  };
                };

                indicator = {
                  error = colors.hex.color1;
                  start = colors.hex.color8;
                  stop = colors.hex.color5;
                };
              };

              hints = {
                fg = colors.hex.foreground;
                bg = colors.hex.background;

                match.fg = colors.hex.color16;
              };

              keyhint = {
                fg = colors.hex.foreground;
                bg = "#CC${colors.inner.hex.background}";

                suffix.fg = colors.hex.color13;
              };

              completion = {
                fg = colors.hex.foreground;
                match.fg = colors.hex.color1;

                category = {
                  fg = colors.hex.foreground;
                  bg = colors.hex.background;

                  border = {
                    top = colors.hex.color8;
                    bottom = colors.hex.color8;
                  };
                };

                odd = {
                  bg = colors.hex.background;
                };

                even = {
                  bg = colors.hex.background;
                };

                item = {
                  selected = {
                    fg = colors.hex.foreground;
                    bg = colors.hex.color16;

                    match.fg = colors.hex.color1;

                    border = {
                      top = colors.hex.color16;
                      bottom = colors.hex.color16;
                    };
                  };
                };

                scrollbar = {
                  fg = colors.hex.foreground;
                  bg = colors.hex.background;
                };
              };

              messages = {
                info = {
                  fg = colors.hex.background;
                  bg = colors.hex.color4;
                };

                error = {
                  fg = if config.nix-styles.isDark then colors.hex.foreground else colors.hex.background;
                  bg = colors.hex.color1;
                };

                warning = {
                  fg = colors.hex.background;
                  bg = colors.hex.color16;
                };
              };

              downloads = {
                bar.bg = colors.hex.background;

                error = {
                  fg = colors.hex.foreground;
                  bg = colors.hex.color1;
                };

                start = {
                  # queue download
                  # fg = colors.hex.color0;
                  # bg = colors.hex.color8;
                  fg = colors.hex.inactive-tab-foreground;
                  bg = colors.hex.inactive-tab-background;
                };

                stop = {
                  # finish download
                  # fg = if (config.nix-styles.isDark) then colors.hex.foreground else colors.hex.background;
                  # bg = colors.hex.color5;
                  fg = colors.hex.selection-foreground;
                  bg = colors.hex.selection-background;
                };
              };
            };
          };

          perDomainSettings = {
            "*.google.com" = {
              content = {
                javascript.clipboard = "access";
              };
            };

            "github.com" = {
              content = {
                javascript.clipboard = "access";
              };
            };

            "*.youtube.com" = {
              content = {
                autoplay = true;
              };
            };
          };

          #---

          greasemonkey =
            let
              dir = ./greasemonkey;
              files = builtins.attrNames (builtins.readDir dir);
              jsFiles = builtins.filter (f: pkgs.lib.hasSuffix ".js" f) files;
            in
            map (file: pkgs.writeText file (builtins.readFile (dir + "/${file}"))) jsFiles;

          searchEngines = {
            "DEFAULT" = "https://www.google.com/search?hl=en&q={}";

            # tailscale
            "ts" = "https://{}.${TAILSCALE_NAME}.ts.net";
            "!xng" = "https://searxng.${TAILSCALE_NAME}.ts.net/search?q={}";

            "!nix" = "https://nixsearch.thekoppe.com/?q={}";
            "!npkg" = "https://search.nixos.org/packages?channel=unstable&query={}";
            "!nw" = "https://wiki.nixos.org/w/index.php?search={}";
            "!hm" = "https://nix-community.github.io/home-manager/options/home-manager/index.html?search={}";

            "!g" = "https://www.google.com/search?hl=en&q={}";
            "!gem" = "https://www.google.com/search?udm=50&q={}";
            "!ddg" = "https://duckduckgo.com/?q={}";
          };

          extraConfig = ''

            # bind with replacement
            config.bind("?", f"open -t {(config.configdir / 'help.html').as_uri()}")

            # auto enter passthrough mode on startpage
            config.set("input.mode_override", "passthrough", (config.configdir / 'startpage/index.html').as_uri())
            config.set("url.default_page", (config.configdir / "startpage/index.html").as_uri())
            config.set("url.start_pages", [(config.configdir / "startpage/index.html").as_uri()])


            # check windows specific options
            import platform

            is_windows = platform.system() == "Windows"

            if is_windows:
                config.set("downloads.location.directory", "~\\Downloads")
                config.set("editor.command", [ "nvim-qt", "{file}" ])
            else:
                ${optionalString (!config.dro1dSystems.home.setup.useStandardNames) ''
                  config.set("downloads.location.directory", "$HOME/download")
                ''}
                ${optionalString config.dro1dSystems.home.setup.useStandardNames ''
                  config.set("downloads.location.directory", "$HOME/Downloads")
                ''}

                ${optionalString config.dro1dSystems.applications.neovim.enable ''config.set("editor.command", [ "kitty", "--class", "floatingMedium", "-e", "nvim", "-f", "{file}" ])''}

                ${optionalString
                  (
                    config.dro1dSystems.applications.xplr.enable
                    && config.dro1dSystems.applications.xplr.isDefaultFileChooser
                  )
                  ''
                    config.set("fileselect.handler", "external")
                    ${optionalString (!config.dro1dSystems.home.setup.useStandardNames) ''
                      config.set("fileselect.folder.command", [ "xplr-picker", "0", "1", "1", "/home/${username}/download", "{}" ])
                      config.set("fileselect.multiple_files.command", [ "xplr-picker", "1", "0", "1", "/home/${username}/download", "{}" ])
                      config.set("fileselect.single_file.command", [ "xplr-picker", "0", "0", "1", "/home/${username}/download", "{}" ])
                    ''}
                    ${optionalString config.dro1dSystems.home.setup.useStandardNames ''
                      config.set("fileselect.folder.command", [ "xplr-picker", "0", "1", "1", "/home/${username}/Downloads", "{}" ])
                      config.set("fileselect.multiple_files.command", [ "xplr-picker", "1", "0", "1", "/home/${username}/Downloads", "{}" ])
                      config.set("fileselect.single_file.command", [ "xplr-picker", "0", "0", "1", "/home/${username}/Downloads", "{}" ])
                    ''}
                  ''
                }
          '';
        };

      }) users;
    };
  };
}
