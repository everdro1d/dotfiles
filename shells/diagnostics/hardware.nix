{ pkgs, ... }: pkgs.mkShell {
  packages = with pkgs; [
    dmidecode
    usbutils
    pciutils
  ];

  shellHook = ''
    echo "Shell 'diagnostics-hardware' Ready"
  '';
}
