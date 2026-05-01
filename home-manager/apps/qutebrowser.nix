{ self, lib, ... }:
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

  qute-proton-pass = ''
    #!/usr/bin/env bash

    MODE="BOTH"

    while getopts "up" opt; do
      case $opt in
        u) MODE="USER_ONLY" ;;
        p) MODE="PASS_ONLY" ;;
        *) exit 1 ;;
      esac
    done

    shift $((OPTIND-1))

    tmp_url="''${QUTE_URL#*://}"
    CLEAN_URL="''${tmp_url%%/*}"

    if [[ -z "$CLEAN_URL" ]]; then
      echo "message-error 'Could not parse domain from $QUTE_URL'" >> "$QUTE_FIFO"
      exit 1
    fi

    echo "message-info 'Fetching Proton Pass data...    Estimate: ~6 seconds'" >> "$QUTE_FIFO"

    MATCHING_DATA=$(pass-cli item list --output json | jq -r --arg url "$CLEAN_URL" '
      first(
        .items[] |
        select(
          .state == "Active" and
          (.content?.content?.Login?.urls[]? | sub("https?://"; "") | rtrimstr("/") == $url)
        ) |
        .content.content.Login |
        [
          ((.username | select(. != null and . != "")) // (.email | select(. != null and . != "")) // "null"),
          (.password // "null")
        ] | @tsv
      )
    ')

    if [[ -z "$MATCHING_DATA" ]]; then
      echo "message-warning 'No credentials found for $CLEAN_URL'" >> "$QUTE_FIFO"
      exit 1
    fi

    IFS=$'\t' read -r USER PASS <<< "$MATCHING_DATA"

    send_keys() {
      echo "fake-key <Ctrl-a><Backspace>$1" >> "$QUTE_FIFO"
    }

    case "$MODE" in
      USER_ONLY)
        if [[ "$USER" != "null" && -n "$USER" ]]; then
          send_keys "$USER"
        else
          echo "message-error 'Username not found or empty.'" >> "$QUTE_FIFO"
        fi
        ;;
      PASS_ONLY)
        if [[ "$PASS" != "null" && -n "$PASS" ]]; then
          send_keys "$PASS"
        else
          echo "message-error 'Password not found or empty.'" >> "$QUTE_FIFO"
        fi
        ;;
      *)
        if [[ "$USER" != "null" && "$PASS" != "null" && -n "$PASS" ]]; then
          echo "fake-key <Ctrl-a><Backspace>$USER<Tab>$PASS" >> "$QUTE_FIFO"
        else
          echo "message-error 'Credentials found, but username or password was empty.'" >> "$QUTE_FIFO"
        fi
        ;;
    esac
  '';

  open-proton-pass = ''
    #!/usr/bin/env bash
    pgrep -f 'proton-pass' && pkill -f 'proton-pass' || proton-pass &
  '';
in
{
  home.file = {
    ".local/share/qutebrowser/userscripts/qute-proton-pass" = {
      text = qute-proton-pass;
      executable = true;
    };

    ".local/share/qutebrowser/userscripts/open-proton-pass" = {
      text = open-proton-pass;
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

        "<Space>u" = "undo";
        "<Space>U" = "undo -w";

        "<Space>vq" = "bookmark-list --tab";
        "<Space>vb" = "bookmark-list --tab --jump";
        "<Space>vh" = "history --tab";
        "<Space>vs" = "view-source";

        "<Space>sf" = "save";
        "<Space>sl" = "cmd-set-text -s :set -t";
        "<Space>ss" = "cmd-set-text -s :set";

        "b" = null;
        "B" = null;

        "baa" = "bookmark-add {url} \"";
        "baA" = "bookmark-add {url} {title}";

        "bad" = "bookmark-add {url:domain} \"";
        "baD" = "bookmark-add {url:domain} {title}";

        "bd" = "bookmark-del {url}";
        "bD" = "bookmark-del {url:domain}";

        "br" = "bookmarks-reload";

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

    greasemonkey = [

    ];

    searchEngines = {
      "DEFAULT" = "https://duckduckgo.com/?q={}";
      "!npkg" = "https://search.nixos.org/packages?channel=unstable&query={}";
      "!nw" = "https://wiki.nixos.org/index.php?search={}";
      "!g" = "https://www.google.com/search?hl=en&q={}";
    };

    extraConfig = ''

    '';
  };
}
