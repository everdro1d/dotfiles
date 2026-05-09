{ self, lib, pkgs, ... }:
let
  # Kanagawa theme colors
  thm_bg="#272a36";
  # qutebrowser takes opacity at the start
  thm_bg_80="#CC272a36";

  thm_fg="#ddd8bb";
  thm_fg_dimmed="#6b6964";
  thm_black="#16161d";
  thm_dark_gray="#2a2a37";
  thm_gray="#363644";
  thm_blue="#7c91c6";
  thm_purple="#9d7dbd";
  thm_purple_lighter="#b178eb";
  thm_red="#c84053";
  thm_green="#89a861";
  thm_orange="#ff9e3b";
  thm_brown="#ad9363";

  LINKDING_URL="https://linkding.axolotl-beardie.ts.net";
in
{
  home.file = {
    ".local/share/qutebrowser/userscripts/qute-proton-pass" = {
      text = builtins.readFile (self + /home-manager/raw/apps/qute-scripts/qute-proton-pass.sh);
      executable = true;
    };

    ".local/share/qutebrowser/userscripts/open-proton-pass" = {
      text = builtins.readFile (self + /home-manager/raw/apps/qute-scripts/open-proton-pass.sh);
      executable = true;
    };

    ".local/share/qutebrowser/userscripts/translate" = {
      text = builtins.readFile (self + /home-manager/raw/apps/qute-scripts/translate.sh);
      executable = true;
    };

    ".local/share/qutebrowser/userscripts/linkding" = {
      text = builtins.readFile (self + /home-manager/raw/apps/qute-scripts/linkding.sh);
      executable = true;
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
        "?" = "open -t ${self}/home-manager/apps/qutebrowser.nix";

        "<F1>" = lib.mkMerge [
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
        "J" = "tab-prev"; #qwerty

        "n" = "scroll up";
        "N" = "tab-next";
        "K" = "tab-next"; #qwerty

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

        "<Space>vq" = "bookmark-list --tab";          # quickmarks
        "<Space>vb" = "open -t ${LINKDING_URL}";      # view linkding page
        "<Space>vlb" = "bookmark-list --tab --jump";  # view local bookmarks
        "<Space>vh" = "history --tab";
        "<Space>vs" = "view-source";

        "<Space>sf" = "save";
        "<Space>sl" = "cmd-set-text -s :set -t";
        "<Space>ss" = "cmd-set-text -s :set";

        "b" = null;
        "B" = null;

        "baa" = "spawn --userscript linkding ${LINKDING_URL}";  # add a bookmark to linkding
        "bs" = "cmd-set-text :open -t ${LINKDING_URL}?q=";      # search linkding bookmarks for the given text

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

      insert = {
        "<Ctrl-b>" = "spawn --userscript qute-proton-pass";
        "<Ctrl-p>" = "spawn --userscript qute-proton-pass -p";
        "<Ctrl-u>" = "spawn --userscript qute-proton-pass -u";
      };
    };

    settings = {
      content = {
        autoplay = false;
        pdfjs = true;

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
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2020.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2021.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2022.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2023.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2024.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2025.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2026.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badware.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/privacy.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badlists.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances-cookies.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances-others.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badlists.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/quick-fixes.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/resource-abuse.txt"
            "https://github.com/uBlockOrigin/uAssets/raw/master/filters/unbreak.txt"
          ];

          whitelist = [];
        };

        headers = {
          do_not_track = true;
          user_agent = "Mozilla/5.0 ({os_info}) AppleWebKit/{webkit_version} (KHTML, like Gecko) {upstream_browser_key}/{upstream_browser_version_short} Safari/{webkit_version}";
        };
      };

      messages.timeout = 5000;

      tabs = {
        show = "multiple";
        indicator.width = 2;
        select_on_remove = "last-used";
      };

      hints = {
        border = "1px solid ${thm_fg}";
        # dvorak
        chars = "aoeuidhtns";
      };

      zoom.default = "90%";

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

      downloads.location.directory = "$HOME/download";
      editor.command = [
        "kitty"
        "--class"
        "floatingMedium"
        "-e"
        "nvim"
        "-f"
        "{file}"
      ];

      fileselect.folder.command = [
        "kitty"
        "--class"
        "floatingMedium"
        "-e"
        "xplr"
        "--write0"
      ];

      input.insert_mode.auto_load = true;

      # --- colors ---
      colors = {
        statusbar = {
          normal = {
            fg = "${thm_fg}";
            bg = "${thm_bg}";
          };

          insert = {
            fg = "${thm_black}";
            bg = "${thm_green}";
          };

          command = {
            fg = "${thm_black}";
            bg = "${thm_brown}";
          };

          caret = {
            fg = "${thm_black}";
            bg = "${thm_blue}";

            selection = {
              fg = "${thm_black}";
              bg = "${thm_purple}";
            };
          };

          passthrough = {
            fg = "${thm_black}";
            bg = "${thm_red}";
          };

          url = {
            fg = "${thm_fg}";

            error.fg = "${thm_red}";
            warn.fg = "${thm_orange}";
            success.http.fg = "${thm_orange}";
            success.https.fg = "${thm_green}";
            hover.fg = "${thm_blue}";
          };
        };

        tooltip = {
          fg = "${thm_fg}";
          bg = "${thm_bg}";
        };

        webpage = {
          bg = "${thm_bg}";

          darkmode = {
            enabled = true;

            algorithm = "lightness-cielab";
            policy = {
              images = "never";
            };
          };

          preferred_color_scheme = "dark";
        };

        tabs = {
          bar.bg = "${thm_dark_gray}";
          even = {
            fg = "${thm_fg_dimmed}";
            bg = "${thm_black}";
          };
          odd = {
            fg = "${thm_fg_dimmed}";
            bg = "${thm_black}";
          };

          selected = {
            even = {
              fg = "${thm_fg}";
              bg = "${thm_bg}";
            };
            odd = {
              fg = "${thm_fg}";
              bg = "${thm_bg}";
            };
          };

          indicator = {
            error = "${thm_red}";
            start = "${thm_fg_dimmed}";
            stop = "${thm_purple}";
          };
        };

        hints = {
          fg = "${thm_fg}";
          bg = "${thm_bg}";

          match.fg = "${thm_orange}";
        };

        keyhint = {
          fg = "${thm_fg}";
          bg = "${thm_bg_80}";

          suffix.fg = "${thm_purple_lighter}";
        };

        completion = {
          fg = "${thm_fg}";
          match.fg = "${thm_red}";

          category = {
            fg = "${thm_fg}";
            bg = "${thm_gray}";

            border = {
              top = "${thm_fg_dimmed}";
              bottom = "${thm_fg_dimmed}";
            };
          };

          odd = {
            bg = "${thm_bg}";
          };

          even = {
            bg = "${thm_bg}";
          };

          item = {
            selected = {
              fg = "${thm_black}";
              bg = "${thm_orange}";

              match.fg = "${thm_red}";

              border = {
                top = "${thm_orange}";
                bottom = "${thm_orange}";
              };
            };
          };

          scrollbar = {
            fg = "${thm_fg}";
            bg = "${thm_bg}";
          };
        };

        messages = {
          info = {
            fg = "${thm_black}";
            bg = "${thm_blue}";
          };

          error = {
            fg = "${thm_fg}";
            bg = "${thm_red}";
          };

          warning = {
            fg = "${thm_black}";
            bg = "${thm_orange}";
          };
        };

        downloads = {
          bar.bg = "${thm_bg}";

          error = {
            fg = "${thm_fg}";
            bg = "${thm_red}";
          };

          start = {
            fg = "${thm_fg}";
            bg = "${thm_fg_dimmed}";
          };

          stop = {
            fg = "${thm_fg}";
            bg = "${thm_purple}";
          };
        };
      };
    };
    #---

    greasemonkey = let
        dir = (self + /home-manager/raw/apps/qute-scripts/greasemonkey);
        files = builtins.attrNames (builtins.readDir dir);
        jsFiles = builtins.filter (f: pkgs.lib.hasSuffix ".js" f) files;
      in
        map (file: pkgs.writeText file (builtins.readFile (dir + "/${file}"))) jsFiles;

    searchEngines = {
      "DEFAULT" = "https://duckduckgo.com/?q={}";
      "!npkg" = "https://search.nixos.org/packages?channel=unstable&query={}";
      "!nw" = "https://wiki.nixos.org/w/index.php?search={}";
      "!g" = "https://www.google.com/search?hl=en&q={}";
    };

    extraConfig = ''

    '';
  };
}
