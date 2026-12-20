{ pkgs, ... }: pkgs.mkShell {
  packages = with pkgs; [
    typst
    typst-live
  ];

  shellHook = ''
    echo "Shell 'languages-typst' Ready"
  '';
}
