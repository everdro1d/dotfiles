{
  pkgs,
  lib,
  inputs,
  self,
  repoUrl ? "https://github.com/everdro1d/dotfiles",
  branch ? "nixos",
  maxDepth ? 2, # 1 = dro1dSystems.<category>.md, 2 = dro1dSystems.<category>/<subcat>.md
}:
let
  eval = lib.evalModules {
    specialArgs = {
      inherit inputs self pkgs;
    };
    modules = [
      {
        options = {
          networking.hostName = lib.mkOption {
            type = lib.types.str;
            default = "docs";
            internal = true;
          };
          system.nixos = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            default = {
              distroName = "NixOS";
              release = lib.trivial.release;
              codeName = lib.trivial.codeName;
            };
            internal = true;
          };
        };
        config._module.check = false;
      }
      ./modules
    ];
  };

  # extra descriptions to add to certain pages
  pageDescriptions = {
    "dro1dSystems.desktop.nix-styles" = ''
      Add themes by defining an attribute set under `nix-styles.themes.<name>`.
      Reference custom attributes (i.e. anything not "colors") like so: `config.nix-styles.themes.''${config.nix-styles.activeTheme}.gtk.iconPackage`.
    '';
  };

  # eval module namespace directly (drops _module, networking, system stubs)
  rootOptions = eval.options.dro1dSystems;

  # detect whether an attrset node is a leaf `mkOption` declaration
  isOption = node: (node._type or null) == "option";

  # check if an attrset has child sub-categories (non-option attrsets)
  hasSubGroups =
    node:
    builtins.isAttrs node
    && !(isOption node)
    &&
      (lib.filterAttrs (n: v: !(lib.hasPrefix "_" n) && builtins.isAttrs v && !(isOption v)) node) != { };

  mkPageDoc =
    path: opts:
    let
      fullPrefixStr = lib.concatStringsSep "." path;
      parentParts = lib.init path;
      stripPrefix = lib.optionalString (parentParts != [ ]) (
        (lib.concatStringsSep "." parentParts) + "."
      );
      pageDesc = pageDescriptions.${fullPrefixStr} or "";

      optionsJsonDrv =
        (pkgs.nixosOptionsDoc {
          options = opts;
          transformOptions =
            opt:
            opt
            // {
              declarations = map (
                decl:
                let
                  relPath = lib.removePrefix (toString ./.) (toString decl);
                in
                {
                  url = "${repoUrl}/blob/${branch}${relPath}";
                  name = "dotfiles${relPath}";
                }
              ) opt.declarations;
            };
        }).optionsJSON;

      parsedOpts = builtins.fromJSON (builtins.readFile "${optionsJsonDrv}/share/doc/nixos/options.json");

      escapePlaceholders = str: lib.replaceStrings [ "<name>" ] [ "&lt;name&gt;" ] str;

      # format to render option sections
      renderOption =
        fullName: meta:
        let
          shortName = lib.removePrefix stripPrefix fullName;
          declLinks = lib.concatMapStringsSep ", " (
            d: if builtins.isAttrs d then "[${d.name}](${d.url})" else "`${toString d}`"
          ) (meta.declarations or [ ]);
        in
        ''
          ## ${escapePlaceholders shortName}

          ${escapePlaceholders (meta.description or "")}

          *Full option:* `${fullName}`

          *Type:* `${meta.type or "unspecified"}`

          ${lib.optionalString (meta ? default) ''
            *Default:*
            ```nix
            ${meta.default.text or (builtins.toJSON meta.default)}
            ```
          ''}

          ${lib.optionalString (meta ? example) ''
            *Example:*
            ```nix
            ${meta.example.text or (builtins.toJSON meta.example)}
            ```
          ''}

          ${lib.optionalString (declLinks != "") ''
            *Declared by:*
            - ${declLinks}
          ''}
        '';

      body = lib.concatStringsSep "\n---\n\n" (lib.mapAttrsToList renderOption parsedOpts);
    in
    pkgs.writeText "page-${lib.last path}.md" ''
      # ${fullPrefixStr}
      ${lib.optionalString (pageDesc != "") "\n${pageDesc}\n"}
      ${body}
    '';

  # build { pages = [ { filePath, doc } ]; summaryLines = [ ... ]; }
  buildTree =
    depth: prefixPath: relDir: node:
    let
      subGroups = lib.filterAttrs (
        n: v: !(lib.hasPrefix "_" n) && builtins.isAttrs v && !(isOption v)
      ) node;
      subGroupNames = builtins.attrNames subGroups;
      indent = lib.concatStrings (builtins.genList (_: "  ") (depth - 1));

      entries = map (
        name:
        let
          subNode = subGroups.${name};
          fullPath = prefixPath ++ [ name ];
          slug = if relDir == "" then name else "${relDir}/${name}";
          canSplitDeeper = depth < maxDepth && hasSubGroups subNode;
        in
        if canSplitDeeper then
          let
            child = buildTree (depth + 1) fullPath slug subNode;
            parentDirectOpts = lib.filterAttrs (n: v: !(lib.hasPrefix "_" n) && isOption v) subNode;
            hasParentOpts = parentDirectOpts != { };
            parentFile = "${slug}/index.md";

            # index page listing sub-categories when parent has no direct options
            subNames = builtins.attrNames (
              lib.filterAttrs (n: v: !(lib.hasPrefix "_" n) && builtins.isAttrs v && !(isOption v)) subNode
            );
            pageDesc = pageDescriptions.${lib.concatStringsSep "." fullPath} or "";
            fallbackIndexDoc = pkgs.writeText "${name}-index.md" ''
              # ${lib.concatStringsSep "." fullPath}
              ${lib.optionalString (pageDesc != "") "\n${pageDesc}\n"}
              Sub-modules under `${lib.concatStringsSep "." fullPath}`:

              ${lib.concatMapStringsSep "\n" (
                sub:
                let
                  subNode' = subNode.${sub};
                  subHasChildren = (depth + 1) < maxDepth && hasSubGroups subNode';
                  target = if subHasChildren then "${sub}/index.md" else "${sub}.md";
                in
                "- [`${sub}`](${target})"
              ) subNames}
            '';
          in
          {
            pages = [
              {
                filePath = parentFile;
                doc = if hasParentOpts then mkPageDoc fullPath parentDirectOpts else fallbackIndexDoc;
              }
            ]
            ++ child.pages;
            summaryLines = [ "${indent}- [${name}](${parentFile})" ] ++ child.summaryLines;
          }
        else
          let
            leafFile = "${slug}.md";
          in
          {
            pages = [
              {
                filePath = leafFile;
                doc = mkPageDoc fullPath subNode;
              }
            ];
            summaryLines = [ "${indent}- [${name}](${leafFile})" ];
          }
      ) subGroupNames;
    in
    {
      pages = lib.concatMap (e: e.pages) entries;
      summaryLines = lib.concatMap (e: e.summaryLines) entries;
    };

  tree = buildTree 1 [ "dro1dSystems" ] "" rootOptions;

  docs-md = pkgs.runCommand "dotfiles-options-md" { } ''
    mkdir -p $out/src

    install -m 644 ${./utils/setup.md} $out/src/README.md

    cat > $out/src/SUMMARY.md << 'EOF'
    # Summary
    - [Overview](README.md)
    ${lib.concatStringsSep "\n" tree.summaryLines}
    EOF

    ${lib.concatMapStringsSep "\n" (p: ''
      mkdir -p "$out/src/$(dirname "${p.filePath}")"
      cp ${p.doc} "$out/src/${p.filePath}"
    '') tree.pages}
  '';

  nsCfg = eval.config.nix-styles;
  lightHex = nsCfg.themes.${nsCfg.lightTheme}.colors;
  darkHex = nsCfg.themes.${nsCfg.darkTheme}.colors;
  defaultBookTheme = if nsCfg.isDark then "ayu" else "light";

  mkThemeCss =
    {
      selector,
      hex,
      isLight ? false,
    }:
    let
      surfaceBg = if isLight then hex.active-tab-background else hex.color0;
      sidebarActiveFg = if isLight then hex.color16 else hex.color11;
    in
    ''
      ${selector} {
        /* Main canvas vs deeper sidebar/code surfaces */
        --bg: ${hex.background} !important;
        --fg: ${hex.foreground} !important;
        --sidebar-bg: ${surfaceBg} !important;
        --sidebar-fg: ${hex.foreground} !important;
        --sidebar-active: ${sidebarActiveFg} !important;
        --sidebar-spacer: ${hex.selection-background} !important;
        --sidebar-header-border-color: ${sidebarActiveFg} !important;
        --scrollbar: ${hex.color8} !important;

        /* Links, inline code, and interactive icons */
        --links: ${hex.color4} !important;
        --inline-code-color: ${hex.color10} !important;
        --icons: ${hex.color13} !important;
        --icons-hover: ${hex.color16} !important;

        /* Cards, blockquotes, dividers, and theme/search popups */
        --quote-bg: ${surfaceBg} !important;
        --quote-border: ${hex.color5} !important;
        --table-border-color: ${hex.selection-background} !important;
        --table-alternate-bg: ${hex.color0} !important;
        --theme-popup-bg: ${surfaceBg} !important;
        --theme-popup-border: ${hex.selection-background} !important;
        --theme-hover: ${hex.selection-background} !important;

        /* Search bar & results */
        --searchbar-bg: ${surfaceBg} !important;
        --searchbar-fg: ${hex.foreground} !important;
        --searchbar-border-color: ${hex.selection-background} !important;
        --searchresults-header-fg: ${hex.color11} !important;
        --searchresults-border-color: ${hex.selection-background} !important;
        --searchresults-li-bg: ${hex.color0} !important;
        --search-mark-bg: ${hex.selection-background} !important;
      }

      /* Headings hierarchy */
      ${selector} .content main h1 {
        color: ${hex.color4};
        border-bottom: 1px solid ${hex.selection-background};
        padding-bottom: 0.35em;
      }

      ${selector} .content main h2 code {
        color: ${hex.color11};
        background-color: ${hex.color0};
        padding: 0.15em 0.45em;
        border-radius: 5px;
        border: 1px solid ${hex.selection-background};
      }

      ${selector} .content main li > strong {
        color: ${hex.color5};
      }

      ${selector} code {
        background-color: ${surfaceBg} !important;
        border: 1px solid ${hex.selection-background};
        border-radius: 6px;
      }

      ${selector} .content main hr {
        border: none;
        border-top: 1px solid ${hex.selection-background};
        margin: 2em 0;
      }
    '';

  customCss = pkgs.writeText "custom.css" ''
    ${mkThemeCss {
      selector = ".light";
      hex = lightHex;
      isLight = true;
    }}
    ${mkThemeCss {
      selector = ".ayu";
      hex = darkHex;
      isLight = false;
    }}
  '';

  docs =
    pkgs.runCommand "dotfiles-docs-site"
      {
        nativeBuildInputs = [ pkgs.mdbook ];
      }
      ''
        cp -r ${docs-md}/src ./src
        mkdir -p ./theme
        cp ${customCss} ./theme/custom.css

        cat > book.toml << EOF
        [book]
        title = "dro1dSystems Docs"
        src = "src"

        [output.html]
        git-repository-icon = "fab-github"
        git-repository-url = "${repoUrl}"
        site-url = "/dotfiles/"
        default-theme = "${defaultBookTheme}"
        preferred-dark-theme = "ayu"
        additional-css = ["theme/custom.css"]
        fold.enable = true
        fold.level = 0
        EOF

        mdbook build -d $out
      '';
in
{
  inherit docs docs-md;
  default = docs;
}
