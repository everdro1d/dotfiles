{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # basic util programs ---
    jq

    # advanced utils & tools ---
    libsecret #gnome keyring

    # gui tools ---
    jetbrains.idea

    # tui tools ---
    clipse #clipboard manager
    bluetui #bluetooth

    # background tools ---
    libnotify
    acpi

    # code libs ---
    # prefer dev shells
  ];
}
