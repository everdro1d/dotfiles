{
  description = "Nix flake for python";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      eachSystem =
        f:
        nixpkgs.lib.foldl' nixpkgs.lib.recursiveUpdate { } (
          map (system: nixpkgs.lib.mapAttrs (_: value: { ${system} = value; }) (f system)) systems
        );
    in
    eachSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        pythonPackages = pkgs.python3Packages;

        pname = "INSERT_PACKAGE_NAME";
        description = "Python application";
        version = "1.0.0";

        # Runtime Python dependencies shared between package and devShell
        pythonDeps =
          ps: with ps; [
            argcomplete
          ];

        app = pythonPackages.buildPythonApplication {
          inherit pname description version;
          pyproject = false;

          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.difference ./. (
              pkgs.lib.fileset.unions [
                ./flake.nix
                ./flake.lock
              ]
            );
          };

          dependencies = pythonDeps pythonPackages;

          nativeBuildInputs = [
            pkgs.makeWrapper
            pythonPackages.argcomplete
          ];

          installPhase = ''
            runHook preInstall

            mkdir -p $out/share/${pname} $out/bin
            cp -r . $out/share/${pname}/
            chmod +x $out/share/${pname}/${pname}.py

            ln -s $out/share/${pname}/${pname}.py $out/bin/${pname}

            wrapProgram $out/bin/${pname} \
              --prefix PYTHONPATH : "${pythonPackages.makePythonPath (pythonDeps pythonPackages)}:$out/share/${pname}" \
              --prefix PATH : "${pkgs.python3}/bin"

            mkdir -p $out/share/bash-completion/completions
            register-python-argcomplete ${pname} > $out/share/bash-completion/completions/${pname}

            mkdir -p $out/share/zsh/site-functions
            register-python-argcomplete -s zsh ${pname} > $out/share/zsh/site-functions/_${pname}

            runHook postInstall
          '';

          meta = {
            description = description;
            mainProgram = pname;
          };
        };
      in
      {
        formatter = pkgs.nixfmt-rfc-style;

        packages.default = app;

        apps.default = {
          type = "app";
          program = "${app}/bin/${pname}";
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            (python3.withPackages (ps: (pythonDeps ps) ++ [ ps.black ]))
            pyright
          ];

          shellHook = ''
            echo "Python dev environment ready"
            echo "try: python3 ${pname}.py"
            eval "$(register-python-argcomplete ${pname}.py)"
          '';
        };

        checks.default = app;
      }
    );
}
