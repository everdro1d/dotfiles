{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # games
    prismlauncher

    # advanced utils & tools ---
    yt-dlp
    proton-pass-cli

    # gui tools ---
    spotify
    proton-vpn
    proton-pass
    synology-drive-client
  ];
}
